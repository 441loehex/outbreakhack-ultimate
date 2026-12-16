extends Node
# One local process for the whole town. Only plain text can leave this node.
signal answered(line:String)
var pid=-1
var url=""
var token=""
var current:HTTPRequest
var started=0
var serial=0

func boot(folder:String):
	var exe=folder.path_join("llama-server.exe")
	var model=folder.path_join("model.gguf")
	if not FileAccess.file_exists(exe) or not FileAccess.file_exists(model): return
	var probe=TCPServer.new()
	if probe.listen(0,"127.0.0.1")!=OK: return
	var port=probe.get_local_port()
	probe.stop()
	url="http://127.0.0.1:%d/v1/chat/completions"%port
	token=Crypto.new().generate_random_bytes(32).hex_encode()
	started=Time.get_ticks_msec()
	pid=OS.create_process(exe,["-m",model,"--host","127.0.0.1","--port",str(port),"--api-key",token,"--no-webui","-c","2048","-t","4","-np","1","-ngl","0"],false)

func alive():
	return pid>0 and OS.is_process_running(pid)

func cancel():
	serial+=1
	if current:
		current.cancel_request()
		current.queue_free()
		current=null

func _exit_tree():
	cancel()
	if alive(): OS.kill(pid)
	pid=-1

func messages(w,a,line):
	var profile="You are %s, a survivor talking face to face in Briar Falls, Ohio, during a 2023 outbreak. %s "%[a.title,a.job]
	profile+="Speak informal English in first person, one or two short sentences, at most 32 words. Answer the latest question directly using prior turns. Be specific and empathetic. Never mention game rules, menus or AI. No stage directions. Don't repeat yourself. Admit uncertainty about unseen events. Never claim to perform actions, change inventory or make deals. "
	profile+="You are %s, near the %s. You feel %s. Health %d/100, bitten %s, bleeding %s. You have %d water and %d cans of beans. "%[a.get("activity","keeping watch"),w.place(w.block(a.pos)), "wary" if a.trust<2 else "friendly",a.hp,a.bite>=0,a.bleed>0,a.bag.count("Water"),a.bag.count("Beans")]
	for event in a.mem.slice(-3): profile+="You "+str(event[1])+". "
	profile+="The other person is a separate survivor. Their belongings, relatives, memories and experiences are theirs alone. When the speaker says my or I, refer to them as your or you in your answer. Never invent a shared past or a pop culture reference."
	var turns=[{"role":"system","content":profile}]
	for entry in a.get("chat",[]):
		turns.append({"role":"user","content":entry[0]})
		turns.append({"role":"assistant","content":entry[1]})
	if asks_for_name(line):
		line+="\nAnswer with the name alone from my earlier messages. If I never told you, say you don't know. No extra detail."
	turns.append({"role":"user","content":line})
	return turns

static func asks_for_name(line):
	var q=line.to_lower().replace("?","").strip_edges()
	return ("what" in q or "remember" in q or "who" in q) and (" my " in q or " i " in q) and ("name" in q or "called" in q)

static func grounded_name(a,answer):
	# A recalled name must have been spoken by the player, never inferred from generated text.
	var words=answer.replace(".","").replace('"',"").strip_edges().split(" ",false)
	if words.is_empty() or words.size()>4: return ""
	var name=" ".join(words)
	for entry in a.get("chat",[]):
		var said=entry[0].to_lower()
		for mark in [".",",","!","?",";",":"]:
			said=said.replace(mark," ")
		if (" "+name.to_lower()+" ") in (" "+said+" "):
			return name+"."
	return ""

func ask(turns):
	cancel()
	var ticket=serial
	var body=JSON.stringify({"messages":turns,"max_tokens":72,"temperature":0.32,"repeat_penalty":1.1,"stream":false})
	var deadline=Time.get_ticks_msec()+30000
	while alive() and Time.get_ticks_msec()<deadline:
		current=HTTPRequest.new()
		add_child(current)
		current.max_redirects=0
		current.body_size_limit=32768
		current.timeout=20.
		var err=current.request(url,["Content-Type: application/json","Authorization: Bearer "+token],HTTPClient.METHOD_POST,body)
		if err!=OK: break
		var result=await current.request_completed
		if ticket!=serial: return
		current.queue_free()
		current=null
		if result[1]==200:
			answered.emit(decode(result[3].get_string_from_utf8()))
			return
		if result[1] not in [0,503] or Time.get_ticks_msec()-started>25000: break
		await get_tree().create_timer(.35).timeout
		if ticket!=serial: return
	cancel()
	answered.emit("")

static func decode(raw):
	var data=JSON.parse_string(raw)
	if not data is Dictionary: return ""
	var choices=data.get("choices")
	if not choices is Array or choices.is_empty() or not choices[0] is Dictionary: return ""
	var message=choices[0].get("message")
	if not message is Dictionary or not message.get("content") is String: return ""
	var line=message.content.replace("\n"," ").replace("\r"," ").strip_edges()
	if line.length()>205: line=line.left(202).rsplit(" ",true,1)[0]+"..."
	return line
