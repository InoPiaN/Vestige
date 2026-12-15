extends RefCounted
## Pure visual selection + transient per-life observation. Never mutates game state.
const DIRECTIONS := {"down":0,"left":1,"up":2,"right":3}
const ROWS := {
	"idle":Vector2i(0,4),"walk":Vector2i(4,8),"run":Vector2i(12,8),
	"melee":Vector2i(20,8),"ranged":Vector2i(28,8),"guard":Vector2i(36,4),
	"dodge":Vector2i(40,6),"hit":Vector2i(46,4),"death":Vector2i(50,6)
}
const CELL := Vector2(72,72)
const FALL_DURATION := 0.6
const RUN_VISUAL_DELAY := 0.55
# Same authoritative speed has no reason to acquire a running silhouette.
# Opt-in comparison only; all 224 source slots remain available.
var sustained_run_preview := false
const DISTANCE_PHASE := 2.0 # Preserve cadence: steps=distance*2.5, 5 frames/unit.
var _history: Dictionary = {}

static func timed_frame(remaining: float, duration: float, count: int) -> int:
	return clampi(floori((1.0-clampf(remaining/duration,0.0,1.0))*count),0,count-1)

static func region(state: String, direction: String, frame: int) -> Rect2:
	var span: Vector2i = ROWS.get(state,ROWS.idle)
	var column: int = DIRECTIONS.get(direction,0)
	return Rect2(Vector2(column*72,(span.x+clampi(frame,0,span.y-1))*72),CELL)

static func choose(p: Dictionary, clock: float, run_hint: bool=false, death_elapsed: float=-1.0) -> Dictionary:
	var direction: String = p.get("direction","left" if int(p.get("facing",1))<0 else "down")
	if not DIRECTIONS.has(direction):
		direction="down"
	var state: String = "idle"
	var frame: int = posmod(floori(clock*3.0),4)
	var visible: bool = true
	var attack: float = float(p.get("attack",0.0)) if p.get("action","attack")=="attack" else 0.0
	var guard: float = float(p.get("guard_time",0.0))
	if not p.get("alive",true):
		state="death"
		visible=death_elapsed>=0.0 and death_elapsed<FALL_DURATION
		frame=clampi(floori(maxf(0.0,death_elapsed)/FALL_DURATION*6.0),0,5)
	elif float(p.get("dodge",0.0))>0.0:
		state="dodge"
		frame=timed_frame(float(p.dodge),0.4,6)
	elif float(p.get("hurt",0.0))>0.0:
		state="hit"
		frame=timed_frame(float(p.hurt),0.22,4)
	elif guard>1.5 or (guard>0.0 and attack<=0.0):
		# Guard skill shares the initial 0.5s attack timer. A later real strike
		# may occur while the two-second guard buff remains active.
		state="guard"
		frame=timed_frame(guard,2.0,4)
	elif attack>0.0:
		var bow: bool = p.get("equipment",{}).get("weapon","none")=="shortbow"
		state="ranged" if bow else "melee"
		if bow:
			var shot: float = float(p.get("shot_time",0.0))
			frame=5+timed_frame(shot,0.2,3) if shot>0.0 else 5+timed_frame(maxf(attack-0.5,0.0),0.2,3)
		else:
			frame=[2,3,4,5,6,7,7,7][timed_frame(attack,0.5,8)]
	elif float(p.get("motion",0.0))>0.0:
		state="run" if run_hint else "walk"
		frame=posmod(floori(float(p.get("steps",0.0))*DISTANCE_PHASE),8)
	var visual := {"state":state,"direction":direction,"frame":frame,"visible":visible}
	if state=="walk":
		# Four raster samples per existing distance slot, no change to logical frame or rules.
		visual["walk_subframe"]=clampi(floori(fposmod(float(p.get("steps",0.0))*DISTANCE_PHASE,1.0)*4.0),0,3)
	return visual

func observe(p: Dictionary, clock: float) -> Dictionary:
	# Presentation-only: no new saved or replicated timers. Fixed decorative
	# actors and dressing previews without a life ID cannot create death events.
	var life: String = String(p.get("life",""))
	if life.is_empty():
		return choose(p,clock)
	var alive: bool = bool(p.get("alive",true))
	var moving: bool = alive and float(p.get("motion",0.0))>0.0 and float(p.get("dodge",0.0))<=0.0
	var old: Dictionary = _history.get(life,{})
	var recent: bool = not old.is_empty() and clock>=float(old.get("seen",clock)) and clock-float(old.get("seen",clock))<=0.5
	var motion_since: float = clock
	if recent and moving and bool(old.get("moving",false)):
		motion_since=float(old.get("motion_since",clock))
	var fall_at: float = -1.0
	if not alive and recent:
		if bool(old.get("alive",false)):
			fall_at=clock
		else:
			fall_at=float(old.get("fall_at",-1.0))
	_history[life]={"seen":clock,"alive":alive,"moving":moving,"motion_since":motion_since,"fall_at":fall_at}
	if _history.size()>128:
		for key in _history.keys():
			if clock-float(_history[key].seen)>10.0:
				_history.erase(key)
	var death_elapsed: float = clock-fall_at if fall_at>=0.0 else -1.0
	return choose(p,clock,sustained_run_preview and moving and clock-motion_since>=RUN_VISUAL_DELAY,death_elapsed)
