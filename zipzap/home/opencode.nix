# vim: et:ts=2:sw=2
{ pkgs, flakes, ... }: {
  programs.opencode = {
    enable = true;
    package = pkgs.unstable.opencode;

    agents = {
      dev-auto = ./opencode/agents/dev-auto.md;
      dev-gsd = ./opencode/agents/dev-gsd.md;
      dev-pragmatist = ./opencode/agents/dev-pragmatist.md;
      dev-refactor = ./opencode/agents/dev-refactor.md;
      dev-reliability = ./opencode/agents/dev-reliability.md;
      plan-auto = ./opencode/agents/plan-auto.md;
      plan-brainstorm = ./opencode/agents/plan-brainstorm.md;
      plan-design-architect = ./opencode/agents/plan-design-architect.md;
      plan-design-pragmatist = ./opencode/agents/plan-design-pragmatist.md;
      plan-design-skeptic = ./opencode/agents/plan-design-skeptic.md;
      plan-design-throwaway = ./opencode/agents/plan-design-throwaway.md;
    };

    skills = {
      git-commit = ./opencode/skills/git-commit;
      language-coach = ./opencode/skills/language-coach;
    };

    settings = {
      autoupdate = true;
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
