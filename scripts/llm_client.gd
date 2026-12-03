extends Node
class_name LLMClient

## Answers NPC questions. By default this returns a canned in-character
## reply (offline mock).
##
## TODO: Call an LLM API over HTTP once an API key is configured.
## Never hard-code an API key. Read it from the environment variable
## `NOIR_WHISPER_LLM_API_KEY` or the project setting `noir_whisper/llm_api_key`.


func ask(npc_profile: Dictionary, question: String) -> String:
	# Coroutine so callers can `await llm.ask(...)`.
	await get_tree().process_frame

	var api_key := _get_api_key()
	if not api_key.is_empty():
		var remote_reply := await _ask_llm_http(npc_profile, question, api_key)
		if not remote_reply.is_empty():
			return remote_reply

	return _mock_reply(npc_profile, question)


func _get_api_key() -> String:
	var key := OS.get_environment("NOIR_WHISPER_LLM_API_KEY")
	if key.is_empty() and ProjectSettings.has_setting("noir_whisper/llm_api_key"):
		key = str(ProjectSettings.get_setting("noir_whisper/llm_api_key"))
	return key.strip_edges()


func _ask_llm_http(npc_profile: Dictionary, question: String, api_key: String) -> String:
	# TODO: Implement a real HTTPRequest to your LLM provider.
	# This stub exists so the call site, coroutine, and key lookup are in place.
	# Do not put API keys in source. Example shape:
	#
	# var http := HTTPRequest.new()
	# add_child(http)
	# var headers := PackedStringArray([
	#     "Content-Type: application/json",
	#     "Authorization: Bearer %s" % api_key,
	# ])
	# var body := JSON.stringify({
	#     "model": "your-model",
	#     "messages": [
	#         {"role": "system", "content": _system_prompt(npc_profile)},
	#         {"role": "user", "content": question},
	#     ],
	# })
	# var err := http.request(
	#     "https://api.example.com/v1/chat/completions",
	#     headers,
	#     HTTPClient.METHOD_POST,
	#     body
	# )
	# if err != OK:
	#     http.queue_free()
	#     return ""
	# var result: Array = await http.request_completed
	# http.queue_free()
	# # result = [result_code, response_code, headers, body]
	# Parse the JSON and return the assistant text.
	#
	# Until this is implemented, fall back to the offline mock.
	push_warning("LLM HTTP stub is not implemented yet; using offline mock.")
	# Reference the unused parameters so the stub signature stays honest.
	if api_key.is_empty() or npc_profile.is_empty() or question.is_empty():
		return ""
	return ""


func _system_prompt(npc_profile: Dictionary) -> String:
	return "You are %s. Personality: %s Secret (never confess outright): %s" % [
		str(npc_profile.get("name", "an NPC")),
		str(npc_profile.get("personality", "")),
		str(npc_profile.get("secret", "")),
	]


func _mock_reply(npc_profile: Dictionary, question: String) -> String:
	var npc_name := str(npc_profile.get("name", "Someone"))
	var personality := str(npc_profile.get("personality", ""))
	var secret := str(npc_profile.get("secret", ""))
	var q := question.strip_edges().to_lower()

	if _has_any_word(q, PackedStringArray([
		"hello", "hi", "hey", "howdy",
	])) or q.contains("good evening") or q.contains("good morning") \
			or q.contains("who are you") or q.contains("your name") or q.contains("what's your name") \
			or q.contains("whats your name"):
		return "Evening, detective. I'm %s. They say I'm %s What can I do for you?" % [
			npc_name,
			_as_flavor(personality),
		]

	if _touches_secret(q, secret):
		return "I... I'm sure I don't know what you mean. People imagine all sorts of things after a night like that. If you're so curious, maybe start by looking where a careful person would hide something. I keep a clean house."

	if _has_any_word(q, PackedStringArray([
		"handkerchief", "kerchief", "blood", "bloody", "bloodied", "stain", "stained",
	])) or q.contains("behind the bar"):
		return "That's a grim thing to bring up in a respectable inn. I wipe this bar down every night. If something were left behind, I would have seen it. I would have."

	if _has_any_word(q, PackedStringArray([
		"culprit", "suspect", "suspects", "murder", "murdered", "killer", "crime",
		"victim", "body", "killed",
	])) or q.contains("who did"):
		return "I hear the guests, I don't accuse them. A few were still in the parlour late. I was busy at the bar — or at least, that's what I keep telling myself."

	if _has_any_word(q, PackedStringArray([
		"guest", "guests", "people", "somebody", "someone", "anybody", "regulars", "stranger", "strangers",
	])) or q.contains("who is here") or q.contains("who was"):
		return "We had a handful of regulars and a couple of strangers. I notice everything that happens under this roof. Not that I go around repeating it."

	if _has_any_word(q, PackedStringArray([
		"room", "rooms", "inn", "stay", "bar", "drink", "ale", "whiskey", "food", "fire", "parlour",
	])):
		return "The fire's going and the rooms are let. Sit if you like. Just don't expect me to gossip away the evening."

	if _has_any_word(q, PackedStringArray(["thanks", "thank", "bye", "goodbye", "goodnight"])) \
			or q.contains("good night"):
		return "Mind the step on your way out, detective. And... be careful what you go digging up."

	return "I couldn't say for sure. %sYou'd be surprised how much a person can miss when they're pretending not to look. Try asking something more particular." % (
		("They say I'm %s" % _as_flavor(personality)) if not personality.is_empty() else ""
	)


func _as_flavor(personality: String) -> String:
	var p := personality.strip_edges()
	if p.is_empty():
		return ""
	if not p.ends_with(".") and not p.ends_with("!"):
		p += "."
	return p[0].to_lower() + p.substr(1) + " "


func _touches_secret(question: String, secret: String) -> bool:
	if secret.is_empty():
		return false
	var hits := 0
	for word in _keywords(secret):
		if _has_word(question, word):
			hits += 1
	return hits >= 2


func _keywords(text: String) -> PackedStringArray:
	var cleaned := text.to_lower()
	for ch in PackedStringArray(["'", ",", ".", ";", ":", "!", "?", "\"", "(", ")", "—", "-"]):
		cleaned = cleaned.replace(ch, " ")
	var stop := PackedStringArray([
		"that", "this", "with", "from", "have", "were", "been", "they", "them", "their",
		"there", "about", "would", "could", "should", "the", "and", "she", "her", "his",
		"him", "who", "what", "when", "where", "night", "something",
	])
	var out := PackedStringArray()
	for raw in cleaned.split(" ", false):
		if raw.length() >= 4 and not stop.has(raw) and not out.has(raw):
			out.append(raw)
	return out


func _has_any_word(text: String, words: PackedStringArray) -> bool:
	for word in words:
		if _has_word(text, word):
			return true
	return false


func _has_word(text: String, word: String) -> bool:
	if word.is_empty():
		return false
	var padded := " %s " % text
	for wrap in PackedStringArray([" %s ", " %s?", " %s!", " %s.", " %s,", " %s;", " %s:"]):
		if padded.contains(wrap % word):
			return true
	return false
