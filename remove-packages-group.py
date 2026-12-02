#!/usr/bin/env python3
"""Run by XcodeGen after it generates the project (`postGenCommand` in project.yml).

XcodeGen shows local packages as folders in a "Packages" group. Xcode lists local packages under
Package Dependencies by themselves, so this removes that group and its folder references. The
packages stay in the project as package references.
"""
import re
import sys

path = "QuizApp.xcodeproj/project.pbxproj"
project = open(path).read()

group = re.search(
    r"\t\t(\w+) /\* Packages \*/ = \{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = \((.*?)\);\n"
    r"\t\t\tname = Packages;\n\t\t\tsourceTree = \"<group>\";\n\t\t\};\n",
    project,
    re.S,
)
if not group:
    sys.exit("remove-packages-group.py: no Packages group found; did XcodeGen change its output?")

group_id, children = group.group(1), group.group(2)
project = project.replace(group.group(0), "")
project = re.sub(rf"\t\t\t\t{group_id} /\* Packages \*/,\n", "", project)
for child_id in re.findall(r"(\w+) /\*", children):
    project = re.sub(rf"\t\t{child_id} /\* [^*]* \*/ = \{{isa = PBXFileReference;[^\n]*\}};\n", "", project)
    if child_id in project:
        sys.exit(f"remove-packages-group.py: {child_id} is still referenced; not removing it safely.")

open(path, "w").write(project)
