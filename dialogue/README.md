# Optional officer dialogue

The Windows game and the Godot editor both use the same local endpoints. No Python or model is required for scripted play.

1. Run Ollama with a locally installed chat model on this computer. Use `ollama list` to see the available tags. A small example is `ollama pull qwen2.5:3b`. Use a local model if you want the conversation to remain on this computer.
2. On the bridge press **O**, select an officer and choose **Open local conversation**. Select **Ollama**, enter the installed tag and send a question. Example: “What else could explain the pattern we heard on Nacre?”
3. For an optional second pass, run the following in the dialogue folder in a Python 3.11+ virtual environment. Leave the terminal open and select **Ollaborate** in the game.

```sh
python -m pip install -r requirements.txt
python sidecar.py
```

Ollama uses [POST /api/chat](https://docs.ollama.com/api/chat) at 127.0.0.1:11434. The [Ollaborate](https://github.com/patha325/ollaborate) adapter at 127.0.0.1:11435 sends the same model two sequential tasks. A continuity editor extracts known facts and uncertainty. The selected officer then answers in character. No game tools are exposed. Stop the adapter with Ctrl+C.

The message includes current story facts, trust, up to four previous exchanges and the typed question. Switching speakers clears the previous conversation. Saved campaign facts inform new conversations. No transcript is saved. Clear chat erases them. Escape cancels the game’s request, although local inference may continue. Replies are fallible advice. Use Sen’s First Light briefing for the recording and scripted choices. If you see a connection error, check the selected tag and service or continue offline.

For developers, `python test_channel.py` uses both loopback ports for test servers. Stop any running Ollama and adapter first, or run the suite on an isolated machine. Import the project once before this check. GODOT can specify a custom executable.
