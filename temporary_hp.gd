extends RefCounted

const HELP="Temporary HP absorb damage before normal HP. They do not heal you, increase maximum HP, or revive an unconscious hero. They do not stack: a new grant replaces them only if larger. Unspent temporary HP remain until a long rest unless their source says otherwise."
const COLOR=Color("#79dbe9")

static func value(h):
	return maxi(0,int(h.get("buffer",h.get("field_buffer",0))))

static func suffix(h):
	return "   |   +%d TEMP HP"%value(h) if value(h)>0 else ""

static func badge(g,parent,h,show_zero=false):
	if value(h)<=0 and not show_zero:return
	var l=g.label(parent,"TEMPORARY HP   %d"%value(h),16,COLOR)
	l.name="TemporaryHP"
	l.tooltip_text=HELP
	l.mouse_filter=Control.MOUSE_FILTER_STOP

static func settle(h,u):
	h.erase("buffer")
	h.field_buffer=value(u)

static func rest(h):
	h.erase("buffer")
	h.erase("field_buffer")
