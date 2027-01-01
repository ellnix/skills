---
name: stored-secrets
description: >
    How to list and securely use secrets such as API keys.
    Uses the system's own `secret-tool` to manage secrets.
    Use this anytime you need a key that is not provided
    to you by the user.
---

# The secret store

The secret store is part of the system store scoped to agents, such as yourself.

The intent is to give you secure scoped access to various services. NEVER query secrets without `scope` set to `agents`.

# How to list secrets

All secrets that you may use have attribute `scope` set to `agents`. Therefore you may run:

```bash
secret-tool search --all scope agents 2>&1 | rg '^(label|attribute\.(.+)) = .*$'
```

Please be mindful, `secret-tool search` will dump the secret as well under a `secret` key, so you have to work around it to exclude the secret from the output (hence the `rg` whitelist in the example above).

The `name` secret-tool attribute can be used as an identifier for each secret.

# How to output secrets

```bash
secret-tool lookup scope agents name $THE_SECRET_YOU_NEED
```

Replace $THE_SECRET_YOU_NEED with the secret from the list earlier. Make sure you are piping this output to something that does not parrot it back, never let it leak into your context. See the "How to handle secrets" section.

# Adding to stored secrets

It's not your responsibility to add secrets to the store. If you need a specific secret from the user, use this store as the medium of sharing. Give the user the `secret-tool` command which will prompt them to provide the secret securely.

```bash
secret-tool store --label "WRITE_LABEL_HERE" scope agents name WRITE_NAME_HERE
```

Replace WRITE_LABEL_HERE and WRITE_NAME_HERE with the label and name, respectively.

# How to handle secrets

- Never store any secret in plaintext
- Never put the secret into your context
- Never write the key itself in the code you run, and never let the shell expand it into an external
command's arguments (`curl -H "Bearer $KEY"`, `curl -H "Bearer $(secret-tool ...)"`), since other processes can
read those. Use the first of these that the command supports:
  1. Process substitution (bash/zsh), which also works for several secrets at once:
     ```bash
     curl -sS \
       -H @<(printf 'Authorization: Bearer %s\n' "$(secret-tool lookup scope agents name NAME_A)") \
       -H @<(printf 'X-Other: %s\n' "$(secret-tool lookup scope agents name NAME_B)") \
       https://api.example.com/
     ```
     The same rule applies inside `<(...)`: `printf` is fine because it is a shell builtin.
  2. Stdin: `secret-tool lookup scope agents name NAME | some-command --password-stdin`
  3. An environment variable, if the command reads it by itself: `GH_TOKEN=$(secret-tool lookup scope agents name NAME) gh ...`. Set it for that one command only. Never `export` it, and never put `env` or `sudo` before the assignment, as this would cause the expanded value to show in `ps`.
- Be careful around `curl -v`, it may echo back a key you put into it. The same applies to other commands that have similar gotchas
- Never pass the secret on to a service that the secret is not explicitly intended for
  - For example: don't attempt to authenticate Github with a Gitlab key
- Never put a secret in the user's clipboard
  - If the user insists they need it, give them a command that outputs the secret, so that they can run it in a separate terminal session outside of your context

# What to do if a secret is leaked

Inform the user immediately. Tell them which secret is leaked and how severe the leak was (where the secret went). Do not repeat the secret itself (that would go against the "don't put the secret in your context" rule).

Most keys can be rotated, so it's typically not a time for panic. A responsible user of this system will make sure to only include rotatable secrets in your secret store.

