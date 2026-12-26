"""Finds or creates the App ID and provisioning profile of the Live Activity
extension with the App Store Connect API, then installs the profile."""
import base64, hashlib, json, os, subprocess, time, urllib.error, urllib.request

import jwt

BUNDLE = os.environ["BUNDLE_ID"] + ".LiveActivity"
ADHOC = os.environ.get("ADHOC") == "true"
KIND = "IOS_APP_ADHOC" if ADHOC else "IOS_APP_STORE"
NAME = "StudyCafe LiveActivity " + ("AdHoc" if ADHOC else "AppStore")

token = jwt.encode(
    {"iss": os.environ["API_ISSUER"], "exp": int(time.time()) + 900,
     "aud": "appstoreconnect-v1"},
    base64.b64decode(os.environ["API_KEY_P8"]),
    algorithm="ES256",
    headers={"kid": os.environ["API_KEY_ID"]},
)


def api(path, body=None):
    request = urllib.request.Request(
        "https://api.appstoreconnect.apple.com/v1/" + path,
        data=json.dumps(body).encode() if body else None,
        headers={"Authorization": "Bearer " + token,
                 "Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(request) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        raise SystemExit(f"{path}: {error.code} {error.read().decode()}")


def rel(kind, ident):
    return {"type": kind, "id": ident}


found = [b for b in api(f"bundleIds?filter[identifier]={BUNDLE}&limit=200")["data"]
         if b["attributes"]["identifier"] == BUNDLE]
bundle = found[0] if found else api("bundleIds", {"data": {
    "type": "bundleIds",
    "attributes": {"identifier": BUNDLE, "name": "Study Cafe Live Activity",
                   "platform": "IOS"}}})["data"]

# The certificate in this build's keychain, matched by its fingerprint.
pem = subprocess.run(
    ["security", "find-certificate", "-a", "-c", "Distribution", "-Z",
     os.environ["KEYCHAIN"]], capture_output=True, text=True, check=True).stdout
local = {line.split()[-1].upper() for line in pem.splitlines()
         if line.startswith("SHA-1")}
certs = [c["id"] for c in api("certificates?limit=200")["data"]
         if hashlib.sha1(base64.b64decode(
             c["attributes"]["certificateContent"])).hexdigest().upper() in local]
if not certs:
    raise SystemExit("the signing certificate is not on the developer account")


def usable(profile):
    if profile["attributes"]["profileState"] != "ACTIVE":
        return False
    plist = base64.b64decode(profile["attributes"]["profileContent"])
    devices_ok = not ADHOC or all(d.encode() in plist for d in udids)
    return devices_ok


devices = []
udids = []
if ADHOC:
    for d in api("devices?filter[status]=ENABLED&limit=200")["data"]:
        if d["attributes"]["deviceClass"] in ("IPHONE", "IPAD", "IPOD"):
            devices.append(d["id"])
            udids.append(d["attributes"]["udid"])

existing = [p for p in api(f"bundleIds/{bundle['id']}/profiles?limit=200")["data"]
            if p["attributes"]["profileType"] == KIND and usable(p)]
if existing:
    profile = existing[0]
else:
    taken = api(f"profiles?filter[name]={NAME.replace(' ', '%20')}&limit=1")["data"]
    name = NAME + (f" {int(time.time())}" if taken else "")
    relationships = {
        "bundleId": {"data": rel("bundleIds", bundle["id"])},
        "certificates": {"data": [rel("certificates", c) for c in certs]},
    }
    if ADHOC:
        relationships["devices"] = {"data": [rel("devices", d) for d in devices]}
    profile = api("profiles", {"data": {
        "type": "profiles",
        "attributes": {"name": name, "profileType": KIND},
        "relationships": relationships}})["data"]

folder = os.path.expanduser("~/Library/MobileDevice/Provisioning Profiles")
os.makedirs(folder, exist_ok=True)
with open(f"{folder}/{profile['attributes']['uuid']}.mobileprovision", "wb") as out:
    out.write(base64.b64decode(profile["attributes"]["profileContent"]))
with open(os.environ["GITHUB_ENV"], "a") as env:
    env.write(f"EXT_PROFILE_NAME={profile['attributes']['name']}\n")
print("extension profile:", profile["attributes"]["name"])
