# Local survivor dialogue

Windows release packages include a CPU-only [llama.cpp b6500](https://github.com/ggml-org/llama.cpp/releases/tag/b6500) server and the official [Qwen2.5 1.5B Instruct Q4_K_M weights](https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct-GGUF/tree/91cad51170dc346986eccefdc2dd33a9da36ead9). The build checks both SHA-256 values in tools/dialogue.ps1 before packaging. The game has no model downloader. The weights and engine are distributed unchanged with license files. No API account is needed.

## How to talk

Press T near a survivor, type your question, press Enter, then wait. The conversation panel identifies the reply source. Esc closes it. If you send another line first, only the new request can update the panel. Local AI can take several seconds, especially at startup. Offline rules can answer direct questions quickly and remain available if the model fails.

Try asking a survivor what they miss about their previous job, then ask for a specific memory. Each survivor receives only their own three recent completed exchanges, recent personal events, job, health, trust, food inventory and immediate surroundings. Entered lines and replies are included in local saves. Don't enter secrets. Early saves acquire a history on the first completed exchange.

## Actions and limitations

Use short commands such as “Trade”, “Yes”, “Wait here”, “Patrol” or “Follow me”. Gameplay actions still require simulation checks. The model only supplies display text. A promise in generated dialogue does not create an order, trade, quest or item. A small model can contradict its earlier answers, invent events or misread tone. The UI limits replies to 205 characters. There is no unlimited memory, remote service or retraining.

## Process and tests

The exported Windows client starts one child server with four CPU threads, a 2048-token context and a random per-run API key on 127.0.0.1. Requests disable redirects. Connection failures during startup retry briefly. A request times out after 20 seconds. Normal exit stops the child. After a crash check Task Manager for a lingering llama-server.exe from this installation before updating. For rollback use the previous portable build in a separate directory.

The Godot editor and ordinary headless tests use the rules. Run godot --headless --script tests/dialogue.gd for routing and speaker isolation. The installed Windows executable accepts --headless -- --dialogue-test for two real inference calls with a synthetic world. This check requires a generated reply on both turns and exactly the recalled name in the second reply. It doesn't establish general accuracy or performance on a specific machine.

For questions about a previously mentioned name the model is asked for just the name. The game checks that the proposed words occurred in this player's recent lines to this particular survivor. A missing or overly elaborate answer triggers a request for a reminder. This narrow check cannot verify relationships or all other factual details.
