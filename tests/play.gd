extends SceneTree
class Fixture extends "res://src/main.gd":
	func persist(): return true

var game
var failed=false

func press(k):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	game._input(e)

func expect(ok,what):
	if not ok:
		printerr("FAIL ",what)
		failed=true

func _initialize():
	call_deferred("play")

func play():
	game=Fixture.new()
	root.add_child(game)
	press(KEY_1)
	expect(game.page=="seed","seed prompt")
	game.submit("2023")
	var w=game.w
	w.step()
	press(KEY_T)
	expect(game.page=="talk","talk")
	game.submit("What was your job before?")
	expect(game.reply==w.actors[1].job,"role")
	press(KEY_ESCAPE)
	for j in 6: w.step(Vector2.LEFT)
	press(KEY_E)
	expect(game.page=="cache","open cache")
	press(KEY_ENTER)
	expect(w.p.bag.size()==9,"take")
	press(KEY_ESCAPE)
	for j in 6: w.step(Vector2.RIGHT)
	for j in 5: w.step(Vector2.DOWN)
	press(KEY_E)
	expect(w.lot(Vector2i.ZERO).open,"door")
	for j in 19: w.step(Vector2.DOWN)
	expect(w.p.pos.y>13 and not w.inside(w.p.pos),"street")
	var foe=w.spawn(w.p.pos+Vector2.RIGHT,true)
	w.step()
	press(KEY_SPACE)
	expect(foe.hp<55,"strike")
	press(KEY_ESCAPE)
	expect(game.page=="pause","pause")
	print("Playable input path: ", "FAILED" if failed else "passed")
	await process_frame
	await process_frame
	await create_timer(0.35).timeout
	game.free()
	quit(1 if failed else 0)
