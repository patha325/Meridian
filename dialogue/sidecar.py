"""Loopback-only optional story editor using Ollaborate's two-agent pipeline."""
import asyncio
import json
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from ollama import AsyncClient
from ollaborate import Agent, Team

async def advise(body):
    model = body['model']
    messages = body['messages']
    if not isinstance(model, str) or not 1 <= len(model) <= 80 or not isinstance(messages, list) or not 2 <= len(messages) <= 10:
        raise ValueError('invalid briefing')
    if not all(m.get('role') in ('user','assistant','system') and isinstance(m.get('content'),str) for m in messages):
        raise ValueError('invalid exchange')
    task = json.dumps(messages, ensure_ascii=False)
    editor = Agent('Continuity', 'Mission continuity editor', model=model,
                   instructions='Extract only established observations and uncertainties relevant to the final question. Do not invent discoveries, issue orders or predict the ending. Two sentences.',
                   options={'temperature': 0.1, 'num_predict': 240})
    roster = {"Alina Sen":"Science","Mara Vale":"Tactical","Samir Idris":"Operations","Jun Park":"Helm"}
    name = next((n for n in roster if messages[0]["content"].startswith(f"You are {n},")), "Alina Sen")
    officer = Agent(name, f"{roster[name]} officer of Meridian", model=model,
                instructions=f'Answer the last captain question as {name} in two short sentences. Use the supplied mission facts and editorial notes. Treat theories as tentative. Never report completing orders or reveal future events.',
                options={'temperature': 0.45, 'num_predict': 240})
    client = AsyncClient(host='http://127.0.0.1:11434', timeout=40, trust_env=False, follow_redirects=False)
    result = await Team(editor, officer, client=client).pipeline(task)
    return result.output.strip()[:420]

class Channel(BaseHTTPRequestHandler):
    def log_message(self, *_):
        pass
    def do_POST(self):
        if self.path != '/api/chat' or self.headers.get('Origin') or self.headers.get_content_type() != 'application/json':
            return self.send_error(403)
        try:
            n=int(self.headers.get('Content-Length',0))
            if not 0 < n <= 32768:
                return self.send_error(413)
            data=json.loads(self.rfile.read(n))
            result=asyncio.run(asyncio.wait_for(advise(data),timeout=85))
        except Exception:
            return self.send_error(502, 'Local briefing unavailable')
        payload=json.dumps({'message':{'role':'assistant','content':result}}).encode()
        self.send_response(200)
        self.send_header('Content-Type','application/json')
        self.send_header('Content-Length',str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

if __name__ == '__main__':
    with ThreadingHTTPServer(('127.0.0.1',11435),Channel) as server:
        print('Meridian advisory channel on 127.0.0.1:11435',flush=True)
        server.serve_forever()
