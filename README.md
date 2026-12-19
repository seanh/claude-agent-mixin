Docker Sandboxes Claude Agent Mixin
===================================

A Docker sandboxes mixin kit that can be used to add Claude Code to a sandbox
with another agent (e.g. OpenCode) so the third-party agent can use your
Claude subscription via Claude's agent SDK.

This is needed because the official claude and claude-mixin kits can't be
combined with the official kits for other agents such as opencode and
opencode-mixin, see: https://github.com/docker/sbx-kits-contrib/issues/577
(if that issue is fixed, this mixin may no longer be needed).

Usage
-----

### First-time setup

 1. Create the sandbox:

    FIXME: Publish snhmnd/claude-agent-mixin to Docker Hub so that this command actually works.

    ```console
    sbx create sbx/opencode:latest --kit snhmnd/claude-agent-mixin:latest --name my-sandbox
    ```

 2. Log in to Claude Code in the sandbox:

    ```console
    sbx exec -it my-sandbox claude
    ```

    Then run `/login` in Claude Code and choose <samp>Claude account with subscription</samp>.

 3. Launch OpenCode in the sandbox and connect it to Claude Agent:

    ```console
    sbx run my-sandbox
    ```

    Then run `/connect` in OpenCode, choose the <samp>Anthropic</samp> provider, and choose <samp>Claude Agent</samp>.

You only have to do the above steps once per sandbox. The Claude code login and
OpenCode connection persist across sandbox restarts, so from now on you can
just do:

```console
sbx run my-sandbox
```

...and use OpenCode right away.

### Reconnecting after recreating the sandbox

After removing a sandbox (not just stopping it) your Claude Code login persists
on the host and will be reused if you create a new sandbox with the same name.
You can just do:

```console
sbx run sbx/opencode:latest --kit snhmnd/claude-agent-mixin:latest --name my-sandbox
```

...and then `/connect` in OpenCode again: no need to launch Claude Code and log
in again.

FIXME: Add the claude-sessions and opencode-sessions mixins so that your
sessions and also the OpenCode->Claude Agent connection persist after sandbox
recreation.
