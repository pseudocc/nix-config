{ pkgs, lib, flakes, modulesPath, ... }:
let
  # Linux 7.3's Intel CVS layer needs the September HAL, whose proprietary
  # libraries require glibc >= 2.43. Keep the whole camera process on one
  # newer userspace, without replacing nixos-26.05's system-wide glibc.
  cameraPkgs = import flakes.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    inherit (pkgs) config;
    overlays = [
      (final: prev: {
        ipu7-camera-bins = final.callPackage
          (flakes.nixpkgs + "/pkgs/by-name/ip/ipu7-camera-bins/package.nix") { };
        ipu7x-camera-hal = final.callPackage
          (flakes.nixpkgs + "/pkgs/by-name/ip/ipu7x-camera-hal/package.nix") { };
      })
    ];
  };
  cameraGst = cameraPkgs.gst_all_1;
  bluetoothPciAddress = "0000:00:14.7";
in
{
  imports = [
    flakes.lanzaboote.nixosModules.lanzaboote
    (modulesPath + "/hardware/cpu/intel-npu.nix")
  ];

  boot.loader.efi.canTouchEfiVariables = true;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
  };

  boot.initrd.systemd.enable = true;
  boot.initrd.availableKernelModules = [ "xhci_pci" "thunderbolt" "nvme" "usb_storage" "sd_mod" ];
  boot.initrd.kernelModules = [ "dm-snapshot" "cryptd" ];
  boot.initrd.luks.devices."cryptroot".device = "/dev/disk/by-label/NIXLUKS";

  boot.kernelPackages = pkgs.linuxPackages_latest.extend (_: prev: {
    # Match PSys's shared declarations to the unmodified in-tree IPU7 core.
    # The vendor-only bus fields otherwise corrupt memory during probe/use.
    ipu7-drivers = prev.ipu7-drivers.overrideAttrs (old: rec {
      version = "20260926_1900_40";
      src = pkgs.fetchFromGitHub {
        owner = "intel";
        repo = "ipu7-drivers";
        tag = version;
        hash = "sha256-JdCtc+BWp9BlhyilVTwpBEWw4zxk/2VfaYfgX0O+vzw=";
      };
      patches = (old.patches or [ ]) ++ [
        (pkgs.fetchpatch {
          url = "https://github.com/intel/ipu7-drivers/pull/120.patch";
          hash = "sha256-J+16bzLhrQ8/FTAaCLSUvbi9DjaWRkP7T8sq+DHBg+g=";
        })
      ];
    });
  });
  boot.kernelModules = [ "kvm-intel" ];
  boot.kernelParams = [ "console=tty1" ];
  boot.extraModulePackages = [ ];

  fileSystems."/" =
    { device = "/dev/disk/by-label/NIXROOT";
      fsType = "ext4";
    };

  fileSystems."/boot" =
    { device = "/dev/disk/by-label/NIXBOOT";
      fsType = "vfat";
      options = [ "fmask=0077" "dmask=0077" ];
    };

  swapDevices =
    [{ device = "/dev/disk/by-label/NIXSWAP"; }
    ];

  nixpkgs.hostPlatform = "x86_64-linux";
  hardware.cpu.intel.npu.enable = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.enableRedistributableFirmware = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
  services.blueman.enable = true;

  # The Piano 2 times out after switching to LE 2M on this Intel controller.
  # A driver reprobe after sleep can restore LE 2M and assign a new HCI index.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="bluetooth", ENV{DEVTYPE}=="host", KERNELS=="${bluetoothPciAddress}", TAG+="systemd", ENV{SYSTEMD_WANTS}+="bluetooth-phy.service"
  '';

  # A normal resume need not produce a udev add event. Don't hold up resume
  # while the controller and BlueZ settle.
  powerManagement.resumeCommands = ''
    ${pkgs.systemd}/bin/systemctl --no-block start bluetooth-phy.service
  '';

  systemd.services.bluetooth-phy = {
    description = "Prefer LE 1M PHY on the Intel Bluetooth controller";
    wantedBy = [ "bluetooth.service" ];
    after = [ "bluetooth.service" ];

    serviceConfig = {
      Type = "oneshot";
      TimeoutStartSec = "45s";
    };

    script = ''
      export LC_ALL=C
      expected=(
        BR1M1SLOT BR1M3SLOT BR1M5SLOT
        EDR2M1SLOT EDR2M3SLOT EDR2M5SLOT
        EDR3M1SLOT EDR3M3SLOT EDR3M5SLOT
        LE1MTX LE1MRX LECODEDTX LECODEDRX
      )

      mgmt() {
        # Never use the default index or talk to an adapter on another bus.
        [[ -d "$device" ]] || return 1
        ${pkgs.coreutils}/bin/timeout 3 ${pkgs.bluez}/bin/btmgmt --index "$index" "$@"
      }

      selected_matches() {
        local output line
        local -a selected
        output="$(mgmt phy 2>/dev/null)" || return 1
        line="$(sed -n 's/^Selected phys: *//p' <<< "$output")"
        read -r -a selected <<< "$line"
        [[ "''${selected[*]}" == "''${expected[*]}" ]]
      }

      for attempt in {1..15}; do
        # Look up the current index each time in case of a reprobe mid-retry.
        for device in /sys/bus/pci/devices/${bluetoothPciAddress}/bluetooth/hci*; do
          hci="''${device##*/}"
          [[ -d "$device" && "$hci" =~ ^hci[0-9]+$ ]] || continue
          index="''${hci#hci}"
          info="$(mgmt info 2>/dev/null)" || continue
          # Wait for BlueZ to power the controller without overriding rfkill
          # or a manually disabled radio.
          grep -qE '^[[:space:]]*current settings:.*[[:space:]]powered([[:space:]]|$)' <<< "$info" || continue
          if selected_matches; then
            echo "$hci: requested PHY selection already active"
            exit 0
          fi
          mgmt phy "''${expected[@]}" || true
          # btmgmt can report failure while returning success; read it back.
          if selected_matches; then
            echo "$hci: verified PHY selection with LE 2M disabled"
            exit 0
          fi
        done
        sleep 1
      done

      echo "Could not verify PHY selection on ${bluetoothPciAddress}: controller unavailable, not powered, or PHY update failed" >&2
      exit 1
    '';
  };

  hardware.ipu7 = {
    enable = true;
    platform = "ipu7x";
  };

  # The relay, GStreamer plugins, HAL and binaries must share the newer libc.
  nixpkgs.overlays = [
    (final: prev: {
      v4l2-relayd = cameraPkgs.v4l2-relayd;
    })
  ];

  services.v4l2-relayd.instances.ipu7.extraPackages = lib.mkForce [
    cameraGst.icamerasrc-ipu7x
  ];
  systemd.services.v4l2-relayd-ipu7.environment.GST_PLUGIN_PATH = lib.mkForce (
    # Scan only the plugins needed by the raw-camera relay. The HAL's linked
    # GStreamer libraries are resolved separately through their RPATHs.
    lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
      cameraGst.gst-plugins-base
      cameraGst.gst-plugins-good
      cameraGst.gstreamer.out
      cameraGst.icamerasrc-ipu7x
    ]
  );

  zsetup.unfree = [
    "ipu7-camera-bins"
    "ipu7-camera-bins-unstable"
    "ivsc-firmware"
    "ivsc-firmware-unstable"
  ];
}
