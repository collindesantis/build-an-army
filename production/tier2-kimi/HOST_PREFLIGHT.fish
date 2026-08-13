# Paste these blocks separately on the Void desktop host before using
# PRIMARY_PROMPT.md. The Blender bridges and BAA Rojo server are persistent
# runit services; no foreground service terminal or VS Code window is required.
# This file intentionally does not start or focus any GUI application.

# 1. Deploy/verify the persistent three-lane Blender bridge first.
cd ~/Git/blender-mcp
sed -n '1,220p' deploy/INSTALL.fish
# Run its reviewed blocks. Expected: three runit services and three 400/406 routes.

# 2. Blender GUI lanes. Open three separate Blender windows/files manually, then:
ss -ltnp | grep -E ':(9876|9886|9896)\b'
# expect: three LISTEN lines, one per Blender process.
# A N-panel addon port=9876; B=9886; C=9896. All-interfaces remains OFF.

# 3. Install/verify the persistent BAA-only Rojo service.
cd ~/Git/build-an-army
sed -n '1,240p' deploy/rojo-build-an-army/INSTALL.fish
# Run its reviewed blocks once. Expected afterward:
sudo sv status rojo-build-an-army
ss -ltnp | grep -E ':34873\b'
curl -fsS -o /dev/null -w 'rojo-http=%{http_code}\n' http://127.0.0.1:34873/
# expect: run:, one loopback listener, rojo-http=200. Close the terminal if desired.

# 4. In Studio A's Rojo plugin, connect once to localhost:34873 and verify project
# name "build-an-army". The project rejects every PlaceId except BAA's. Never
# connect Studio A to the Studio B serve.
# Leave Studio A in edit mode and visibly parked on a workspace/monitor if you
# want Kimi's Studio screenshot review to proceed without focus theft.

# 5. Start the primary from the Git root so /git is writable across repos.
cd ~/Git
agent pi --model kimi-coding/k3 --thinking max --name baa-tier2-kimi
# Paste build-an-army/production/tier2-kimi/PRIMARY_PROMPT.md.
