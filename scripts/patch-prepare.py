import pathlib
import re
import sys

path = pathlib.Path(sys.argv[1])
text = path.read_text()

text = text.replace('CONFIGURATIONS=-debug-and-release', 'CONFIGURATIONS=-release', 1)
text = text.replace('    buildTd Debug\n', '', 1)
text = re.sub(
    r'    mkdir Debug\.x86_64\n(?:(?!mkdir Release)[^\n]*\n)*?(?:    lipo [^\n]* -output Debug/[^\n]*\n)+',
    '', text)


def replace(old, new):
    global text
    if text.count(old) != 1:
        sys.exit('prepare.py changed, not found: ' + old.strip())
    text = text.replace(old, new)


replace('def runStages():\n', '''linkedStages = {
    'libavif': ['dav1d'],
    'ffmpeg': ['opus', 'dav1d', 'openh264', 'libvpx'],
    'libheif': ['ffmpeg'],
    'crashpad': ['zlib'],
    'qt_' + qt: ['zlib', 'mozjpeg', 'libwebp', 'liblcms2'],
    'tg_owt': ['mozjpeg', 'openssl3', 'opus', 'libvpx', 'openh264', 'ffmpeg'],
    'tde2e': ['openssl3', 'zlib'],
}

def linkedCacheKey(stage):
    keys = [computeCacheKey(stage)]
    for name in linkedStages.get(stage['name'], []):
        keys += [other['key'] for other in stages if other['name'] == name and 'key' in other]
    return hashlib.sha1(';'.join(keys).encode('utf-8')).hexdigest()

def runStages():
''')
replace("stage['key'] = computeCacheKey(stage)\n", "stage['key'] = linkedCacheKey(stage)\n")
replace('        writeCacheKey(stage)\n', '''        writeCacheKey(stage)
        subprocess.run(['/bin/bash', '/work/workspace/scripts/prune-stage.sh', stage['name']], check=True)
''')

path.write_text(text)
