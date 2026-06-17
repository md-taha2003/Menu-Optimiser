const headers = { "Content-Type": "application/json" };

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers });
}

Deno.serve(async (request: Request) => {
  if (request.method !== "POST") {
    return json({ error: "Method not allowed" }, 405);
  }

  const openAiKey = Deno.env.get("OPENAI_API_KEY");
  if (!openAiKey) {
    return json({ error: "OPENAI_API_KEY is not configured" }, 500);
  }

  try {
    const body = await request.json();
    const text = typeof body?.text === "string" ? body.text.trim() : "";
    if (!text || text.length > 30000) {
      return json({ error: "Text must contain between 1 and 30000 characters" }, 400);
    }

    const response = await fetch("https://api.openai.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Authorization": `Bearer ${openAiKey}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        model: "gpt-4.1-mini",
        temperature: 0,
        messages: [
          {
            role: "system",
            content:
              "Extract menu dishes from OCR text. Ignore headings, allergens, addresses, and opening hours. Preserve concise descriptions. Return prices as numbers without currency symbols.",
          },
          { role: "user", content: text },
        ],
        response_format: {
          type: "json_schema",
          json_schema: {
            name: "menu_dishes",
            strict: true,
            schema: {
              type: "object",
              additionalProperties: false,
              required: ["dishes"],
              properties: {
                dishes: {
                  type: "array",
                  items: {
                    type: "object",
                    additionalProperties: false,
                    required: ["name", "description", "price"],
                    properties: {
                      name: { type: "string" },
                      description: { type: "string" },
                      price: { type: "number" },
                    },
                  },
                },
              },
            },
          },
        },
      }),
    });

    if (!response.ok) {
      const detail = await response.text();
      console.error("OpenAI error", response.status, detail);
      return json({ error: "Menu parsing provider failed" }, 502);
    }

    const result = await response.json();
    const content = result?.choices?.[0]?.message?.content;
    if (typeof content !== "string") {
      return json({ error: "Menu parsing returned no content" }, 502);
    }
    return json(JSON.parse(content));
  } catch (error) {
    console.error("parse-menu error", error);
    return json({ error: "Unable to parse menu" }, 500);
  }
});
