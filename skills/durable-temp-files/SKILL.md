---
name: durable-temp-files
description: >
    How to keep your temp files in a durable directory outside of `/tmp`
    so they survive reboots. Always use this skill when you need to
    create ANY temporary files.
---

Temp files in this system are created in temporary directories that you provision with an expiration date. Don't use `/tmp` for two reasons:
1. It gets cleared after every reboot
2. In some system configurations it's held in RAM, which can be an issue with large data

# Provisioning a temp dir

You have two scripts available inside this very skill in the `scripts/` subdir:

1. `provision-temp-dir.rb`
   Accepts two positional arguments: `name` and `days_until_expiration`, in that order. Creates the temporary directory and echoes its path back to you along with additional information.
   Rule of thumb: 7 days by default, and 30 or more for anything that needs to persist longer. This is only a rule of thumb: feel free to choose your own expiration.
2. `prune-temp-dirs.rb`
   Deletes all expired temp dirs. Does not run on a timer, relies on you seeing this and running it. Always run it before `provision-temp-dir.rb`. Essentially it's triggered lazily.

The process is very simple. Prune temp dirs. Create a new temp dir with a name of your choosing. The temp dir is yours: do what you like with it.
