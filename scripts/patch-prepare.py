import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()

changes = [
    (r'CONFIGURATIONS=-debug-and-release', 'CONFIGURATIONS=-release'),
    (r'    buildTd Debug\n', ''),
    (r'    mkdir Debug\.x86_64\n(?:(?!mkdir Release)[^\n]*\n)*?(?:    lipo [^\n]* -output Debug/[^\n]*\n)+', ''),
    (r'( +)cargo add --path \.\./wallet-engine\n', r'\1cp ../wallet-engine/Cargo.lock .\n\g<0>'),
    (r'( +)writeCacheKey\(stage\)\n(?!\n*def )',
        r"\g<0>\1subprocess.run(['/bin/bash', '/work/workspace/scripts/prune-stage.sh', stage['name']], check=True)\n"),
]
for pattern, replacement in changes:
    text, count = re.subn(pattern, replacement, text)
    print(str(count) + ' x ' + pattern.splitlines()[0][:50])

path.write_text(text)
