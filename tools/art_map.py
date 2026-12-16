#!/usr/bin/env python3
"""Write the activity-to-picture map into lib/art.dart.

Every activity in assets/activities.json names its own picture in its "art"
field. This script turns that into the const map the app reads, between the
markers in art.dart, so the picture is a decision about the activity and the
map cannot drift from the content.
"""
import json, pathlib, re, sys

root = pathlib.Path(__file__).resolve().parent.parent
content = json.loads((root / 'assets/activities.json').read_text())
art = (root / 'lib/art.dart').read_text()

subjects = set(re.findall(r"'([a-z-]+)': _s", art))
missing_art = [a['id'] for a in content['activities'] if not a.get('art')]
unknown = sorted({a['art'] for a in content['activities'] if a.get('art') not in subjects})
if missing_art or unknown:
    print('activities with no picture:', missing_art[:10])
    print('pictures that do not exist:', unknown)
    sys.exit(1)

lines = ['const artByActivity = <String, String>{']
for a in content['activities']:
    lines.append("  '%s': '%s'," % (a['id'], a['art']))
lines.append('};')
block = '\n'.join(lines)

start = '// <art-map>\n'
end = '// </art-map>\n'
new = re.sub(re.escape(start) + r'.*?' + re.escape(end), start + block + '\n' + end, art, flags=re.S)
if new == art:
    print('art map markers not found')
    sys.exit(1)
(root / 'lib/art.dart').write_text(new)
print('mapped %d activities onto %d pictures' % (len(content['activities']), len({a['art'] for a in content['activities']})))
