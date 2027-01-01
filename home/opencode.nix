# vim: et:ts=2:sw=2
{ pkgs, flakes, ... }: {
  xdg.configFile."opencode/plugins/cool-agents".source = ./opencode/plugins/cool-agents;

  programs.opencode = {
    enable = true;
    package = pkgs.unstable.opencode;

    agents = {
      cool-design = ./opencode/agents/cool-design.md;
      cool-dev = ./opencode/agents/cool-dev.md;
    };

    skills = {
      get-shit-done = ./opencode/skills/get-shit-done;
      git-commit = ./opencode/skills/git-commit;
      git-worktree = ./opencode/skills/git-worktree;
      language-coach = ./opencode/skills/language-coach;
      persona-mimics = ./opencode/skills/persona-mimics;
      swarm-it = ./opencode/skills/swarm-it;
    };

    cli = {
      attention = {
        notification = true;
        sound = true;
      };
    };

    settings = {
      autoupdate = true;
      agents.build.hidden = true;
      agents.plan.hidden = true;
      instructions = [ "${./opencode/instructions/nixos-use.md}" ];
      provider = rec {
        office = {
          npm = "@ai-sdk/openai-compatible";
          name = "Canonical Beijing Office";
          options.baseURL = "http://${flakes.qwen-vllm.server}/v1";
          models."qwen3.8-flash-next" = {
            name = "Qwen 3.8 Flash Next";
            attachment = true;
            reasoning = true;
            interleaved.field = "reasoning_content";
            tool_call = true;
            temperature = true;
            limit = {
              context = 262144;
              output = 16384;
            };
            variants = {
              none.reasoningEffort = "none";
              low.reasoningEffort = "low";
              medium.reasoningEffort = "medium";
              xhigh.reasoningEffort = "xhigh";
            };
          };
        };
        taipei-lab = office // {
          name = "Canonical Taipei Lab";
          options.baseURL = "http://${flakes.qwen-vllm.server-taipei}/v1";
        };
        office-forward = office // {
          name = "Canonical Beijing Office (SSH Forward)";
          options.baseURL = "http://${flakes.qwen-vllm.forward}/v1";
        };
      };
    };
  };
}
