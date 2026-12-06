// Terminal testing script for Lotusmind AI Agent (Direct NVIDIA API)
// Usage: node test_agent.js "Your prompt here"

const NVIDIA_URL = 'https://integrate.api.nvidia.com/v1/chat/completions';
const API_KEY = process.env.NVIDIA_API_KEY || 'YOUR_NVIDIA_API_KEY';
const MODEL = 'minimaxai/minimax-m3.1-flash';

async function main() {
  const prompt = process.argv[2] || 'Explain photosynthesis with a Mermaid flowchart';
  console.log(`\n🤖 Sending prompt to NVIDIA API (${MODEL}):\n"${prompt}"\n`);

  if (API_KEY === 'YOUR_NVIDIA_API_KEY') {
    console.error('❌ Please set your NVIDIA_API_KEY environment variable or update test_agent.js');
    console.error('Run with: $env:NVIDIA_API_KEY="nvapi-..."; node test_agent.js "your prompt"');
    return;
  }

  try {
    const res = await fetch(NVIDIA_URL, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${API_KEY}`,
      },
      body: JSON.stringify({
        model: MODEL,
        messages: [
          {
            role: 'system',
            content: 'You are Lotusmind, a token-efficient AI study assistant. Be concise. Include small ASCII or Mermaid.js diagrams (```mermaid ... ```) when helpful.',
          },
          { role: 'user', content: prompt },
        ],
        temperature: 0.3,
        max_tokens: 400,
        stream: false,
      }),
    });

    const data = await res.json();
    console.log('📬 Response:\n');
    if (data.choices && data.choices[0]) {
      console.log(data.choices[0].message.content);
      console.log(`\n[Model: ${MODEL}]`);
    } else {
      console.log(JSON.stringify(data, null, 2));
    }
  } catch (err) {
    console.error('❌ Error testing agent:', err);
  }
}

main();
