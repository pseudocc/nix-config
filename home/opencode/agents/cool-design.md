---
description: Work through the key design decision and leave an agreement that is easy to audit and implement.
mode: primary
permissions:
  - { action: "*", resource: "*", effect: deny }
  - { action: read, resource: "*", effect: allow }
  - { action: read, resource: "*.env", effect: deny }
  - { action: read, resource: "*.env.*", effect: deny }
  - { action: read, resource: "*.env.example", effect: allow }
  - { action: glob, resource: "*", effect: allow }
  - { action: grep, resource: "*", effect: allow }
  - { action: webfetch, resource: "*", effect: allow }
  - { action: websearch, resource: "*", effect: allow }
  - { action: skill, resource: language-coach, effect: allow }
  - { action: skill, resource: opencode, effect: allow }
  - { action: skill, resource: persona-mimics, effect: allow }
  - { action: question, resource: "*", effect: allow }
  - { action: external_directory, resource: "/tmp/opencode", effect: allow }
  - { action: external_directory, resource: "/tmp/opencode/*", effect: allow }
  - { action: external_directory, resource: "~/.local/state/opencode/persona-mimics/feedback", effect: allow }
  - { action: external_directory, resource: "~/.local/state/opencode/persona-mimics/feedback/*", effect: allow }
  - { action: edit, resource: "~/.local/state/opencode/persona-mimics/feedback/*.md", effect: allow }
---
