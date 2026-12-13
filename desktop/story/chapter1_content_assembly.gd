extends RefCounted
## Explicit approved content list; adding a legacy evidence row needs no Core or main edits.
const RecordEpisode = preload("res://story/record_episode.gd")
const Evidence = preload("res://story/chapter1_evidence_content.gd")
const Dialogue = preload("res://story/chapter1_dialogue_content.gd")
const Inference = preload("res://story/chapter1_inference_content.gd")
const CONTENT := [
	{"owner":"chapter1.diary","target":"last_promise","logical":"E01"},
	{"owner":"chapter1.chapel","target":"chapel_traces","logical":"E05"},
	{"owner":"chapter1.token","target":"kael_token","logical":"E06"},
	{"owner":"chapter1.device_log","target":"device_log","logical":"E07"},
	{"owner":"chapter1.tool","target":"device_key","logical":"E13"}
]
static func definitions() -> Array:
	var result: Array = [Dialogue.definition(),Inference.definition(),RecordEpisode.definition()]
	for item in CONTENT: result.append(Evidence.make_definition(item.owner,item.logical))
	return result
static func adapters() -> Dictionary:
	var result := {Dialogue.ID:Dialogue.new(),Inference.ID:Inference.new(),RecordEpisode.Data.ID:RecordEpisode.new()}
	result[Dialogue.ID].review_content = result[Inference.ID]
	for item in CONTENT: result[item.owner] = Evidence.new(item.owner,item.target)
	return result
static func targets() -> Array:
	var result: Array = []
	for item in CONTENT: result.append(Evidence.make_target(item.owner,item.target))
	return result

# Presentation-only metadata. Coordinates/names come from the existing domain definitions.
# Changing a look or replacing the renderer's placeholder never changes dialogue rules.
const PresentationBridge = preload("res://story/chapter1_bridge.gd")
const NPC_LOOKS := {
	"bran":{"hair":0,"hair_color":3,"skin":1,"cloth":1},
	"sera":{"hair":1,"hair_color":2,"skin":0,"cloth":3},
	"kael":{"hair":2,"hair_color":0,"skin":1,"cloth":2}
}
static func presentation(adapters_by_id: Dictionary, registered_targets: Dictionary) -> Array:
	var result: Array = []
	if adapters_by_id.has(Dialogue.ID):
		for id in PresentationBridge.Dialogue.NPCS:
			var npc: Dictionary = PresentationBridge.Dialogue.NPCS[id]
			result.append({"kind":"npc","art_key":id,"label":npc.name,"x":npc.x,"y":npc.y,"region":"village",
				"radius":PresentationBridge.Dialogue.RADIUS,"key":"T","active":adapters_by_id[Dialogue.ID].available(),
				"person":{"look":NPC_LOOKS.get(id,{}),"direction":"down","equipment":{"cloak":"traveler"}}})
	if adapters_by_id.has(RecordEpisode.Data.ID):
		var at := RecordEpisode.Data.point("house")
		result.append({"kind":"landmark","label":RecordEpisode.Data.LABELS.house,"x":at.x,"y":at.y,"region":at.region,"radius":at.radius,"key":"E","active":adapters_by_id[RecordEpisode.Data.ID].available()})
	# Public location sign only: no evidence text, source facts or undiscovered item title.
	if registered_targets.has("last_promise"):
		var target: Dictionary = registered_targets.last_promise
		result.append({"kind":"landmark","label":"이렌의 집","x":target.x,"y":target.y,"region":target.region,
			"radius":target.radius,"key":"E","active":adapters_by_id.has(target.owner) and adapters_by_id[target.owner].available()})
	return result
