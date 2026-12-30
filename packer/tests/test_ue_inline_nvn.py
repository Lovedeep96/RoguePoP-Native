"""shader_split.ue_inline_shaders: bare NVN1 shader records without an LSLG front (as in Unreal Engine 5.x
GlobalShaderCache-SP_GLSL_SWITCH_MOBILE.bin and IoStore export bundles). Synthetic data only; no game files."""
import os
import struct
import sys
import types
import unittest
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / 'packer'))
_had = os.environ.get('DM_GAME'); os.environ['DM_GAME'] = '010029B0118E8000'
import shader_split as ss
if _had is None: del os.environ['DM_GAME']
else: os.environ['DM_GAME'] = _had

try:
    import lz4.block  # noqa: F401
except ModuleNotFoundError:
    _lz4 = types.ModuleType('lz4')
    _lz4_block = types.ModuleType('lz4.block')
    def _no_lz4(*args, **kwargs):
        raise RuntimeError('lz4 unavailable')
    _lz4_block.decompress = _no_lz4
    _lz4.block = _lz4_block
    sys.modules['lz4'] = _lz4
    sys.modules['lz4.block'] = _lz4_block


def make_gfx_code(sph_stage_type, body=0x50):
    code = bytearray(0x30 + body)
    code[:4] = ss.GFX_MAGIC
    struct.pack_into('<I', code, 0x30, 0x0061 | (sph_stage_type << 10))
    return bytes(code)


def make_cs_code(body=0x50):
    code = bytearray(0x30 + body)
    code[:4] = ss.CS_MAGIC
    return bytes(code)


def make_ctl(code_len, nctl=0x880, version=0):
    ctl = bytearray(nctl)
    ctl[:4] = ss.CTL_MAGIC
    if version:
        struct.pack_into('<I', ctl, 4, version)
    struct.pack_into('<I', ctl, 0x20, nctl)
    struct.pack_into('<I', ctl, 0x704, code_len)
    return bytes(ctl)


def bare_nvn(code, nctl=0x880, version=0, tail=24):
    ctl = make_ctl(len(code), nctl=nctl, version=version)
    return struct.pack('<I', len(code)) + code + struct.pack('<I', len(ctl)) + ctl + bytes(tail)


def lslg_nvn(tag, code, nctl=0x880, tail=24):
    rec = b'LSLG' + tag.encode('latin1') + bytes(10) + bare_nvn(code, nctl=nctl, tail=tail)
    return struct.pack('<I', len(rec)) + rec


class UeInlineBareNvn(unittest.TestCase):
    def test_finds_vs_ps_cs_without_lslg(self):
        vs = make_gfx_code(1)
        ps = make_gfx_code(5)
        cs = make_cs_code()
        blob = b'\0' * 16 + bare_nvn(vs) + b'\xff' * 12 + bare_nvn(ps) + b'\xaa' * 8 + bare_nvn(cs)
        out = []
        ss.ue_inline_shaders(blob, '/test/GlobalShaderCache-SP_GLSL_SWITCH_MOBILE.bin', out)
        self.assertEqual([r[1] for r in out], ['vs', 'ps', 'cs'])
        self.assertEqual([r[3] for r in out], [vs, ps, cs])
        self.assertTrue(all(len(r[2]) == 0x880 and r[2][:4] == ss.CTL_MAGIC for r in out))

    def test_does_not_double_count_uncompressed_lslg(self):
        vs = make_gfx_code(1)
        blob = lslg_nvn('SV', vs)
        out = []
        ss.ue_inline_shaders(blob, '/test/Material.uexp', out)
        self.assertEqual(len(out), 1)
        self.assertEqual(out[0][1], 'vs')
        self.assertEqual(out[0][3], vs)

    def test_rejects_mismatched_length_nvn2_and_bad_magic(self):
        vs = make_gfx_code(1)
        bad_len = bytearray(bare_nvn(vs))
        struct.pack_into('<I', bad_len, 0, len(vs) - 4)
        bad_nvn2 = bare_nvn(vs, version=0xc9)
        bad_magic = bare_nvn(b'\xde\xad\xbe\xef' + bytes(0x7c))
        bad_nctl = bare_nvn(vs, nctl=0x720)
        blob = bytes(bad_len) + bad_nvn2 + bad_magic + bad_nctl + ss.CTL_MAGIC
        out = []
        ss.ue_inline_shaders(blob, '/test/Bad.uexp', out)
        self.assertEqual(out, [])


if __name__ == '__main__':
    unittest.main()
