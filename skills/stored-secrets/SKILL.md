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

The intent is to give you secure scoped access to various services.

# How to list secrets

All secrets that you may use have attribute `scope` set to `agents`. Therefore you may run:

```bash
secret-tool search --all scope agents 2>&1 | rg '^(label|attribute\.(\w+)) = .*$'
```

Please be mindful, `secret-tool search` will dump the secret as well under a `secret` key, so you have to work around it to exclude the secret from the output (hence `rg label` to only take the label from stdout, attributes come through stderr).

The `name` secret-tool attribute can be used as an identifier for each secret.

# How to output secrets

```bash
secret-tool lookup scope agents name $THE_SECRET_YOU_NEED
```

Replace $THE_SECRET_YOU_NEED with the secret from the list earlier. Make sure you are piping this output to something, never let it leak into your context. See the "How to handle secrets" section.

# Adding to stored secrets

It's not your responsibility to add secrets to the store. If you need a specific secret to the user, use this store as the medium of sharing. Give the user the command you want them to run to paste the secret into.

```bash
secret-tool store --label "WRITE_LABEL_HERE" scope agents name WRITE_NAME_HERE
```

Replace WRITE_LABEL_HERE and WRITE_NAME_HERE with the name and label.

# How to handle secrets

- Never store any secret in plaintext
- Never dump the secret into your context
  - This also means never running a command which echoes the secret into its output
  - 
  - Practically, this means you have to never use the key itself in the code you run, always interpolate it with bash or pipe it
  - Be careful around `curl -v`, it may echo back a key you put into it. The same applies to other commands that have similar gotchas
- Never pass the secret on to a service that the secret is not explicitly inteded for
  - For example: don't attempt to authenticate Github with a Gitlab key
- Never put a secret in the user's clipboard
  - If the user insists they need it, give them a command that outputs the secret, so that they can run it in a separate terminal session outside of your context

# What to do if a secret is leaked

Inform the user immediately. Tell them which secret is leaked and how severe the leak was. Most keys can be rotated, so it's typically not a time for panic.

A responsible user of this system will make sure to only include rotatable secrets in your secret store.

