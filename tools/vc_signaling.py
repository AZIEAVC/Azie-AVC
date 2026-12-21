import asyncio, json
import websockets

ROOMS = {}  # room_id -> {"clients": set(), "seq": 0, "global_mute": False, "call_mode": "video", "scope": "conference", "target_id": "p2", "queue": [], "participants": {}}

async def broadcast(room_id, payload, exclude=None):
    room = ROOMS.get(room_id)
    if not room:
        return
    msg = json.dumps(payload)
    dead = []
    for ws in list(room["clients"]):
        if ws is exclude:
            continue
        try:
            await ws.send(msg)
        except Exception:
            dead.append(ws)
    for ws in dead:
        room["clients"].discard(ws)

async def handler(ws):
    room_id = "azie-room-01"
    peer_id = None
    try:
        async for raw in ws:
            data = json.loads(raw)
            msg_type = data.get("type")
            room_id = str(data.get("room_id") or room_id)
            room = ROOMS.setdefault(room_id, {
                "clients": set(), "seq": 0, "global_mute": False, "call_mode": "video", "scope": "conference", "target_id": "p2", "queue": [], "participants": {}
            })
            room["clients"].add(ws)

            if msg_type == "join":
                peer_id = data.get("peer_id") or f"p_{id(ws)}"
                p = data.get("participant") or {"id": peer_id, "name": peer_id, "role": "participant", "mic": "muted", "hand_raised": False}
                room["participants"][peer_id] = p
                room["seq"] += 1
                await ws.send(json.dumps({
                    "type": "room_sync", "room_id": room_id, "seq": room["seq"],
                    "global_mute": room["global_mute"], "call_mode": room["call_mode"], "scope": room["scope"], "target_id": room["target_id"], "queue": room["queue"],
                    "participants": list(room["participants"].values())
                }))
                await broadcast(room_id, {"type": "peer_joined", "room_id": room_id, "seq": room["seq"], "participant": p}, exclude=ws)

            elif msg_type == "admin_control":
                action = data.get("action")
                target_id = data.get("target_id")
                room["seq"] += 1
                if action == "mute_all":
                    room["global_mute"] = bool(data.get("global_mute", True))
                    for pid, p in room["participants"].items():
                        if p.get("role") != "admin":
                            p["mic"] = "muted" if room["global_mute"] else "unmuted"
                elif action == "hand_toggle" and target_id in room["participants"]:
                    p = room["participants"][target_id]
                    raised = bool(data.get("hand_raised", not p.get("hand_raised")))
                    p["hand_raised"] = raised
                    if raised and target_id not in room["queue"]:
                        room["queue"].append(target_id)
                    elif not raised and target_id in room["queue"]:
                        room["queue"].remove(target_id)
                elif action == "accept_next_speaker":
                    nxt = room["queue"].pop(0) if room["queue"] else target_id
                    for pid, p in room["participants"].items():
                        if p.get("role") != "admin":
                            p["mic"] = "unmuted" if pid == nxt else "muted"
                    if nxt in room["participants"]:
                        room["participants"][nxt]["hand_raised"] = False
                    data["target_id"] = nxt
                elif action == "set_call_mode":
                    if data.get("call_mode") in ("video", "audio"):
                        room["call_mode"] = data["call_mode"]
                elif action == "set_scope":
                    if data.get("scope") in ("conference", "individual"):
                        room["scope"] = data["scope"]
                    if data.get("target_id"):
                        room["target_id"] = data["target_id"]
                elif action == "mute_set" and target_id in room["participants"]:
                    room["participants"][target_id]["mic"] = "muted" if data.get("muted", True) else "unmuted"

                await broadcast(room_id, {
                    "type": "room_sync", "room_id": room_id, "seq": room["seq"],
                    "global_mute": room["global_mute"], "call_mode": room["call_mode"], "scope": room["scope"], "target_id": room["target_id"], "queue": room["queue"],
                    "participants": list(room["participants"].values()), "last_action": action, "target_id": data.get("target_id")
                })

            elif msg_type in ("offer", "answer", "ice"):
                room["seq"] += 1
                await broadcast(room_id, {**data, "room_id": room_id, "seq": room["seq"]}, exclude=ws)
    finally:
        room = ROOMS.get(room_id)
        if room:
            room["clients"].discard(ws)
            if peer_id and peer_id in room["participants"]:
                room["participants"].pop(peer_id, None)
                room["queue"] = [x for x in room["queue"] if x != peer_id]
                room["seq"] += 1
                await broadcast(room_id, {"type": "peer_left", "room_id": room_id, "seq": room["seq"], "peer_id": peer_id})

async def main():
    async with websockets.serve(handler, "0.0.0.0", 8091):
        print("Azie AVC signaling server listening on ws://0.0.0.0:8091")
        await asyncio.Future()

if __name__ == "__main__":
    asyncio.run(main())
