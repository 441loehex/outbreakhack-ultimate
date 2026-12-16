extends SceneTree
var failed=false
func check(ok):
	if not ok:
		failed=true
		printerr("Dialogue check failed ",get_stack())

func _initialize():
	var w=preload("res://src/world.gd").new()
	var brain=preload("res://src/dialogue.gd").new()
	w.start(2023,0)
	w.focus=1
	var a=w.actors[1]
	var before=var_to_bytes([a.bag,w.p.bag,a.follow,a.trust])
	for prompt in ["I miss my dog Milo. How do you handle loneliness?","What was my dog's name?","Where did you grow up?","How do we stay alive?","Would you give me advice?","What if I follow you?","Do you miss work?","Tell me about your family","I don't trust the water","What should we do about the infected?"]:
		w.talk(prompt,true)
		check(w.open_question)
	check(before==var_to_bytes([a.bag,w.p.bag,a.follow,a.trust]) and w.offer==-1 and not a.get("holding",false))
	a.chat=[["My dog is Milo","How old is he?"]]
	check("Milo" in str(brain.messages(w,a,"Who?")))
	check(not "Milo" in str(brain.messages(w,w.actors[2],"Who?")))
	check(brain.asks_for_name("Do you remember what I called my cat?"))
	check(brain.grounded_name(a,"Milo")=="Milo.")
	check(brain.grounded_name(a,"Sam")=="")
	check(brain.grounded_name(a,"My dog was Milo.")=="")
	check(brain.decode("{}")=="")
	check(brain.decode(JSON.stringify({"choices":[{"message":{"content":"Hello"}}]}))=="Hello")
	w.talk("Could you please wait here?",true)
	check(a.holding and not w.open_question)
	a.trust=3
	w.talk("Trade?",true)
	check(w.talk("Yes",true)=="Deal.")
	check(w.talk("Yes",true)!="Deal.")
	print("Model routing, speaker isolation, response parsing, commands and confirmation passed: ",not failed)
	brain.free()
	quit(1 if failed else 0)
