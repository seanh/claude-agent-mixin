Docker Sandboxes Claude Agent Mixin
===================================

A Docker Sandboxes mixin kit that can be used to add Claude Code to a sandbox
with another agent (e.g. OpenCode) so the third-party agent can use your
Claude subscription via Claude's agent SDK.

This is needed because the official claude and claude-mixin kits can't be
combined with the official kits for other agents such as the opencode and
opencode-mixin kits, see: https://github.com/docker/sbx-kits-contrib/issues/577
(if that issue is fixed, this mixin may no longer be needed).

Usage
-----

We're going to use OpenCode in this README but nothing about claude-agent-mixin
is OpenCode-specific: it should also work with other agent kits for any agent
that supports the Claude Agent SDK for connecting to Claude.

### First-time setup

 1. Create the sandbox:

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

You only have to do the above steps once per sandbox. The Claude Code login and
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

If you want the OpenCode connection to persist as well, so you don't even have
to re-run `/connect` in OpenCode, add the
[opencode-sessions](https://hub.docker.com/r/sbx/opencode-sessions) mixin kit.
This will also persist your OpenCode session history:

```console
sbx run sbx/opencode:latest --kit sbx/opencode-sessions --kit snhmnd/claude-agent-mixin:latest --name my-sandbox
```

Security
--------

The official claude and claude-mixin kits use the Docker Sandboxes proxy to
inject your Claude credentials into outbound network requests to Anthropic
APIs without the credentials ever entering the sandbox.

_This kit_ has to allow Claude to store your credentials in plain text in the
`~/.claude/.credentials.json` file in the sandbox, which is Claude Code's
default behavior on Linux. This means the agent or anything else running in the
sandbox can read and potentially exfiltrate your credentials.

Your Claude credentials are also stored in plain text on the host machine where
any process running with the necessary user permissions can read them. This
host copy of the credentials persists even after removing the sandbox so that
you don't have to `/login` again if you create a new sandbox with the same
sandbox name.

To remove the credentials from both the sandbox and the host either do
`/logout` in Claude Code before removing the sandbox, or remove the Claude
config directory from the host machine, for example on macOS (replace
`my-sandbox` with your sandbox's name):

```console
sbx rm my-sandbox
rm -rf ~/Library/Application\ Support/com.docker.sandboxes/sandboxes/kit-host-mounts/6884a6a67f1b4004dc6e993dfe1ff323d0420f23525b402c083e92cbfe1d36f9/c9b51666e851b8f53636fa4aebd81831b62ef8e84f2d0c0fe70b3493ad3d34a1/my-sandbox
```

If you think your token may have been leaked, you must also remove it from your
Claude account settings to prevent it from being used.

Unlike the official kits, this kit stores the entire `~/.claude` config
directory on the host, so if you remove the sandbox and then create a new
sandbox with the same name any compromised Claude Code config, hooks, etc, will
be transferred to the new sandbox. To remove the persisted Claude config,
remove the host directory as shown above.
