#!/usr/bin/env python3
"""Build only the Ensoniq edition. Never invoke the archival deployment scripts."""
from pathlib import Path
import os
import re
import shutil
import subprocess
import tempfile

RELEASE = Path(__file__).resolve().parent
ROOT = RELEASE.parent
INPUT = RELEASE / 'inputs'
OUT = RELEASE / 'build'
INC = os.environ.get('MERLIN_INC', '/usr/local/share/merlin32/asminc/')
VOLUME = 'AZTECSONIQ'


def run(directory, *args):
    p = subprocess.run(args, cwd=directory, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    log = p.stdout.decode(errors='replace')
    if p.returncode or 'Error :' in log or '[Error]' in log:
        raise SystemExit(log)
    return log


def assemble(work):
    # Apply the reviewable changes to scratch copies only.
    for src in [*ROOT.glob('*.s'), RELEASE/'system.s', RELEASE/'kernel.s', INPUT/'modes.s']:
        shutil.copyfile(src, work/src.name)
    run(work, 'patch', '-s', '-F', '0', '-p1', '-i', str(RELEASE/'compat.patch'))
    for source in ('patcher', 'ninjatrackerplus', 'kernel', 'system'):
        run(work, 'merlin32', '-V', INC, source+'.s')
    kernel = (work/'kernel').read_bytes()
    program = (work/'AZTEC.SYSTEM').read_bytes()
    assert len(kernel) <= 0xc00 and program.endswith(kernel)
    return program


def game_image():
    game = bytearray((INPUT/'AZTEC.1#000000').read_bytes())
    assert len(game) == 35*4096

    def hook(address, before, after):
        # Same offsets as the boot copies in kernel.s.
        pos = address + (0x20000 if address < 0x2000 else 0x17000)
        old, new = bytes.fromhex(before), bytes.fromhex(after)
        assert len(old) == len(new) and game[pos:pos+len(old)] == old, hex(address)
        game[pos:pos+len(old)] = new

    hook(0x1beb, '4c0056', '4c09a0')      # SAVEONE -> persist, then Help
    hook(0x5605, '20e756', '200ca0')      # accept lowercase Help keys
    hook(0x1b4d, '4c966f', '4c0fa0')      # HOTSTART -> reset input stack
    hook(0x91e0, '5c96020e', '4c03a0ea')  # restored track 20 -> ProDOS Quit
    game[0x225df] = 0                     # no save in a new volume
    return game


def pack(work):
    payload = bytearray(0x260000)

    def put(addr, content, end):
        assert 0x0a0000 <= addr and addr+len(content) <= end <= 0x300000, hex(addr)
        start = addr-0x0a0000
        payload[start:start+len(content)] = content

    sound = {i: (ROOT/'sounds'/f'aztec{i}.ntp').read_bytes() for i in (1, 2)}
    table = (work/'soundfx_list.s').read_text()
    ptrs = re.findall(r'^snd_pntr_(\w+)\s*=\s*\$([0-9A-Fa-f]+)\s*\+ startbank([12])', table, re.M)
    sizes = dict(re.findall(r'^snd_len_(\w+)\s*=\s*(\d+)', table, re.M))
    assert len(ptrs) == len(sizes) == 55
    for name, offset, bank in ptrs:
        assert int(offset,16)+int(sizes[name]) <= len(sound[int(bank)]), name

    put(0x0a0000, (ROOT/'music/credits.ntp#D50008').read_bytes(), 0x0e0000)
    put(0x0e0000, (work/'patcher').read_bytes(), 0x0f0000)
    put(0x0f0000, (work/'ntpplayera').read_bytes(), 0x100000)
    put(0x100000, (ROOT/'music/title.ntp#D50008').read_bytes(), 0x140000)
    put(0x140000, sound[1], 0x1f0000)
    put(0x1f0000, sound[2], 0x260000)
    put(0x260000, game_image(), 0x283000)
    # $28:5000..CFFF is reserved for restoring and writing saves.
    art = 'entrance guard1 boom bigsnake jaguar professor trex lightfire waterroom idol1 idol1 idol2 idol3 idol4'
    for i, name in enumerate(art.split()):
        picture = (ROOT/'graphics/ART'/f'{name}.shr#c10000').read_bytes()
        addr = 0x290000 + i*32768
        assert len(picture) == 32768
        put(addr, picture, addr+32768)
    splash = (ROOT/'graphics/ad_title_c1_1/TITLESCRN#C10000').read_bytes()
    assert len(splash) == 32768
    return splash + payload


def main():
    OUT.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=OUT) as tmp:
        work = Path(tmp)
        program = assemble(work)
        files = {
            'PRODOS#FF0000': (INPUT/'PRODOS#FF0000').read_bytes(),
            'AZTEC.SYSTEM#FF2000': program,
            'AZTEC.DATA#060000': pack(work),
            'AZTEC.SAVE#060000': b'\xff'*16384,  # allocate all blocks for first save
        }
        disk = work/'aztec_ensoniq.po'
        run(work, 'cadius', 'CREATEVOLUME', disk, VOLUME, '5120KB')
        for filename, data in files.items():
            (work/filename).write_bytes(data)
            run(work, 'cadius', 'ADDFILE', disk, '/'+VOLUME, filename)
        run(work, 'cadius', 'CHECKVOLUME', disk)
        print(run(work, 'cadius', 'CATALOG', disk))
        disk.replace(OUT/disk.name)


if __name__ == '__main__':
    main()
