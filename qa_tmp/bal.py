import json
d=json.load(open("data/balance.json"))
print(json.dumps(d.get("level_1"), indent=2))
print("stealth:", json.dumps(d.get("stealth"), indent=2))
print("phase:", json.dumps(d.get("phase"), indent=2))
