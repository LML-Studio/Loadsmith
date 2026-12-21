"""Run the reviewed Lua 5.1 cases with Lupa, from the project root."""
from pathlib import Path
from lupa.lua51 import LuaRuntime

if __name__ == "__main__":
    path = Path("tests/run-probes.lua")
    LuaRuntime().execute(path.read_text(encoding="utf-8-sig"), name="@tests/run-probes.lua")
