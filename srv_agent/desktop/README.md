This directory contains launcher scripts for starting Xvfb + openbox + x11vnc + noVNC + Tint2 desktop environments.
The agent is expected to start ephemeral desktop environments it needs to use by itself.

`SKILL.md` contains a example skill file you may provide to your agent to supply knowledge needed to properly launch
desktops. It does NOT automatically become the agent's skill on container build — you must install it into your DSH
profile according to the conventions of the skills infrastructure you use.
