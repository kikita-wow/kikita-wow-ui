"""Load packaged addons in TOC order using Lua 5.1 and a strict WoW path resolver."""
import argparse
import itertools
from pathlib import Path
from zipfile import ZipFile
import xml.etree.ElementTree as ET

from lupa.lua51 import LuaRuntime


def read_package(path):
    with ZipFile(path) as archive:
        names = [name for name in archive.namelist() if not name.endswith("/")]
        roots = {name.split("/", 1)[0] for name in names}
        if len(roots) != 1:
            raise ValueError(f"{path}: expected one addon folder")
        root = roots.pop()
        files = {name[len(root) + 1:]: archive.read(name) for name in names}
    toc = files[root + ".toc"].decode("utf-8-sig")
    entries = []
    for line in toc.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "/" in line:
            raise ValueError(f"{root}: invalid TOC separator: {line}")
        filename = line.replace("\\", "/")
        if filename == "Bindings.xml":
            raise ValueError(f"{root}: Bindings.xml is loaded automatically")
        if filename not in files:
            raise ValueError(f"{root}: missing TOC file: {filename}")
        entries.append(filename)
    if "Bindings.xml" in files:
        if ET.fromstring(files["Bindings.xml"]).tag != "Bindings":
            raise ValueError(f"{root}: invalid Bindings.xml root")
    return root, files, entries


def load_order(packages, mock):
    lua = LuaRuntime(unpack_returned_tuples=True)
    lua.execute(mock)
    lua.execute("""
        local loaded={}
        function IsAddOnLoaded(name) return loaded[name] == true end
        function MarkLoaded(name) loaded[name]=true end
        function InterfaceOptions_AddCategory() end
    """)
    assert lua.eval("KikitaUI == nil")
    first_ui = None
    has_ui = False
    for root, files, entries in packages:
        namespace = lua.table()
        for filename in entries:
            if filename.endswith(".lua"):
                try:
                    lua.execute(files[filename].decode("utf-8"), root, namespace)
                except Exception as error:
                    raise RuntimeError(f"{root}/{filename}: {error}") from error
        lua.globals().MarkLoaded(root)
        assert lua.eval("KikitaUI and KikitaUI.apiVersion == 1"), root
        assert lua.eval("KikitaUI.Dialog and KikitaUI.Button and KikitaUI.Frame"), root
        current = lua.eval("KikitaUI")
        if first_ui is not None and not has_ui and root != "KikitaWoWUI":
            assert lua.eval("function(a,b) return rawequal(a,b) end")(first_ui, current), root
        if first_ui is None:
            first_ui = current
        has_ui = has_ui or root == "KikitaWoWUI"
    lua.execute("""
        assert(KikitaUI.Dialog(nil, "Test", 400, 300))
        assert(KikitaUI.Button(UIParent, {label="Test"}))
        assert(KikitaUI.Input(UIParent, 200, "Test"))
    """)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("zip", nargs="+", type=Path)
    args = parser.parse_args()
    packages = [read_package(path) for path in args.zip]
    mock = Path(__file__).with_name("mock.lua").read_text(encoding="utf-8")
    ui = [p for p in packages if p[0] == "KikitaWoWUI"]
    consumers = [p for p in packages if p[0] != "KikitaWoWUI"]
    for package in packages:
        load_order([package], mock)
    count = len(packages)
    for order in itertools.permutations(consumers):
        load_order(order, mock)
        count += 1
        if ui:
            load_order(ui + list(order), mock)
            load_order(list(order) + ui, mock)
            count += 2
    print(f"PASS: {len(packages)} ZIP packages, {count} Lua 5.1 load orders")


if __name__ == "__main__":
    main()
