---
name: using-graphical-desktops
description: "The environment provides primitives for launching and controlling ephemeral graphical desktop environments. Read instructions here when you are told to or otherwise have to use a desktop environment."
---

The environment provides primitives for launching and controlling ephemeral graphical desktop environments.

## When to use

The interactions with the desktop environments can only be done with ad-hoc command-line tools (the Cua driver CLI),
so it is not considered very efficient or reliable.

Use graphical desktop stuff only when you believe the necessity of doing so. If the task can be more easily accomplished
with pure command line or the PinchTab browser (if you have access to it), avoid graphical desktops.

## Launching a desktop

Unlike in conventional desktop operating systems, there is not one persistent "global" desktop environment that you can
use right away. The "ephemeral desktop environments" are more like Vite dev servers — you start one as a background task,
interact with it, and are responsible for shutting it down when no longer needed.

There are 64 "desktop slots" in total, numbered 10–73. You must choose a desktop slot to start your desktop
environment in. Unless instructed to do so, never attempt to use an existing active desktop instance you did not launch
and did not know where it came from.

To get a list of all currently free desktop slot numbers, run:

```
$ free-desktop-slots
```

To launch your own desktop environment, run the following as a **background** Bash task:

```
$ serve-desktop --state <state_dir> <slot>
```

The `<state_dir>` must be a directory that is writable under your current permission preset.
A subdirectory containing the scripts and sockets needed for manipulating the desktop will be created inside this directory.
If you need to later manipulate the desktop, you need to choose a location that will persist across bash calls,
so locations inside `/tmp` might not qualify. `./tmpfs` in the workspace (if pre-existing) is generally the ideal location —
files here persist across bash calls, and automatically disappears in case the environment reboots unexpectedly,
leaving no garbage behind.
Such subdirectory will be automatically removed if the desktop shuts down normally. If you would like to keep it,
use the `--keep-state` argument.
If the script says that the slot is already in use, re-choose another slot number. If no slot is available, do not
try to hack your way around the slot limit since doing so will likely break things. Tell the user to free up some slots.

The desktop environment is lightweight and should start very quickly.
Once successfully started, instructions about how to interact with the desktop will be printed by this command.
The command is blocking, so NEVER run it as a foreground task or you will be blocked.

To shut the desktop down, also follow the instructions printed by the `serve-desktop` command.
Avoid stopping it by killing the background job: job_kill may translate into an actual SIGKILL,
and doing so will skip graceful shutdown and the auto-removal of the state subdirectory, and may even leave orphans behind.

If the user may want to observe or interact with the desktop environment, simply tell them the desktop slot number you are using.
With the slot number, the user will be able to do so in a separate preconfigured dashboard, so you need not to worry about how.

## Permissions

The launched desktop environment will be subject to the permission preset of the current session at the time of the launch,
similar to a Vite dev server launched as a background task.
For example, when launched with `workspace-write`, it will not be able to write to stuff outside the workspace.

Due to the security complications of X11, NEVER request to launch a desktop environment
under `danger-full-access` via permission preset escalation.

## The persistent desktop

Slot 73 might be pre-occupied by a harness-wide persistent desktop. Such persistent desktop exists purely for technical
purposes such as hosting and enabling the observation of the PinchTab browser. It has very limited permissions,
therefore hardly useful for any other purposes.

It is obviously NOT a "global" desktop meant for your use right away.
So treat it as an "unknown" desktop that you should not interact with directly. Always launch your own one.
