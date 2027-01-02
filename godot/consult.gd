extends Node
# Advisory channel only. No callable actions or access to the mission controller.
signal answer(text: String)
const DIRECT="http://127.0.0.1:11434/api/chat"
const COUNCIL="http://127.0.0.1:11435/api/chat"
const FAILED="No local reply. Check the service and installed model, or return to the scripted conversation."
var history: Array=[]
var model="qwen3:8b"
var council=false
var pending: HTTPRequest
var question=""
var last_reply="Ask about the pulse, the escort, or Sen’s concerns."
var generation=0
var officer=0
const Watch=preload("res://watch.gd")

func set_officer(i):
 if i==officer: return
 cancel()
 officer=i
 history.clear()
 last_reply="Ask "+Watch.NAMES[i]+" about the current assignment."

func cancel():
 generation+=1
 if is_instance_valid(pending):
  pending.cancel_request()
  pending.queue_free()
 pending=null

func submit(text:String, facts:String):
 if pending!=null or text.strip_edges()=="" or model.strip_edges()=="": return false
 question=text.strip_edges().left(480)
 var messages=[{"role":"system","content":"You are "+Watch.NAMES[officer]+", Meridian’s "+Watch.ROLES[officer]+" officer. "+Watch.VOICES[officer]+" Answer the captain naturally, in character, in at most three sentences. Discuss uncertainty. Never claim an order was executed, reveal future discoveries, or invent readings. You cannot issue orders or alter the mission. Current authoritative facts override prior speculation. "+facts}]
 messages.append_array(history)
 messages.append({"role":"user","content":question})
 var payload={"model":model,"messages":messages,"stream":false,"think":false,"options":{"temperature":.48,"num_predict":160}}
 pending=HTTPRequest.new()
 pending.timeout=90 if council else 45
 pending.max_redirects=0
 pending.body_size_limit=65536
 add_child(pending)
 pending.request_completed.connect(receive.bind(generation))
 var err=pending.request(COUNCIL if council else DIRECT,["Content-Type: application/json"],HTTPClient.METHOD_POST,JSON.stringify(payload))
 if err!=OK:
  cancel()
  last_reply=FAILED
  answer.emit(last_reply)
  return false
 return true

func receive(result,code,_headers,data,token):
 if token!=generation: return
 cancel()
 var reply=""
 if result==HTTPRequest.RESULT_SUCCESS and code==200:
  var obj=JSON.parse_string(data.get_string_from_utf8())
  if obj is Dictionary and obj.get("message") is Dictionary:
   var value=obj.message.get("content")
   if value is String: reply=value.strip_edges().left(420)
 if reply!="":
  history.append_array([{"role":"user","content":question},{"role":"assistant","content":reply}])
  while history.size()>8: history.pop_front()
  last_reply=reply
 else: last_reply=FAILED
 answer.emit(last_reply)
