import sys
import pywikibot
from pathlib import Path

site = pywikibot.Site("en", "warcraftwiki")
root = Path(".wow")

files = [
	[root / "scribunto" / "gametype" / "function.lua",     "Module:Wowapi/data/gametype/function"],
	[root / "scribunto" / "gametype" / "event.lua",        "Module:Wowapi/data/gametype/event"],
	[root / "scribunto" / "gametype" / "widget.lua",       "Module:Wowapi/data/gametype/widget"],
	[root / "scribunto" / "gametype" / "scriptobject.lua", "Module:Wowapi/data/gametype/scriptobject"],

	[root / "scribunto" / "system" / "system.lua",         "Module:Wowapi/data/system"],
	[root / "scribunto" / "system" / "function.lua",       "Module:Wowapi/data/system/function"],
	[root / "scribunto" / "system" / "event.lua",          "Module:Wowapi/data/system/event"],
	[root / "scribunto" / "system" / "table.lua",          "Module:Wowapi/data/system/table"],

	[root / "scribunto" / "patch" / "standard" / "function.lua", "Module:Wowapi/data/patch/standard/function"],
	[root / "scribunto" / "patch" / "standard" / "event.lua",    "Module:Wowapi/data/patch/standard/event"],

	[root / "scribunto" / "patch" / "forever" / "function.lua",    "Module:Wowapi/data/patch/forever/function"],

	[root / "scribunto" / "patch" / "tbc" / "function.lua", "Module:Wowapi/data/patch/tbc/function"],

	[root / "scribunto" / "patch" / "mists" / "function.lua", "Module:Wowapi/data/patch/mists/function"],
	[root / "scribunto" / "patch" / "mists" / "event.lua",    "Module:Wowapi/data/patch/mists/event"],

	[root / "scribunto" / "patch" / "vanilla" / "function.lua", "Module:Wowapi/data/patch/vanilla/function"],

	[root / "scribunto" / "predicate" / "function.lua",        "Module:Wowapi/data/predicate/function"],
	[root / "scribunto" / "predicate" / "event.lua",           "Module:Wowapi/data/predicate/event"],
	[root / "scribunto" / "predicate" / "secretargument.lua",  "Module:Wowapi/data/predicate/secretargument"],
	[root / "scribunto" / "predicate" / "secretaspect.lua",    "Module:Wowapi/data/predicate/secretaspect"],
	[root / "scribunto" / "predicate" / "forbiddenaspect.lua", "Module:Wowapi/data/predicate/forbiddenaspect"],
	[root / "scribunto" / "predicate" / "secrettag.lua",       "Module:Wowapi/data/predicate/secrettag"],
]

def getFileText(p):
	f = open(p)
	lines = f.readlines()
	return "".join(lines)

def saveFile(text, wikipath):
	page = pywikibot.Page(site, wikipath)
	# only update the data section
	end_marker = "-- <END DATA>"
	end_index = page.text.find(end_marker)
	if end_index != -1:
		page.text = text + page.text[end_index:]
	else:
		page.text = text
	page.save(summary = sys.argv[1])

def main():
	for v in files:
		text = getFileText(v[0])
		saveFile(text, v[1])
	print("done upload")

if __name__ == "__main__":
	main()
