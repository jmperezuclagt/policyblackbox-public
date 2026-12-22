const ANTHROPIC_TIMEOUT_MS = 50_000;

export class AnthropicTimeoutError extends Error {
  constructor(message = "Document analysis timed out. Please try again.") {
    super(message);
    this.name = "AnthropicTimeoutError";
  }
}

/** Fetch Anthropic with an AbortController timeout so hung calls fail cleanly. */
export async function fetchAnthropic(
  apiKey: string,
  body: unknown,
  extraHeaders: Record<string, string> = {},
): Promise<Response> {
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), ANTHROPIC_TIMEOUT_MS);
  try {
    return await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: {
        "x-api-key": apiKey,
        "anthropic-version": "2023-06-01",
        "content-type": "application/json",
        ...extraHeaders,
      },
      body: JSON.stringify(body),
      signal: controller.signal,
    });
  } catch (err) {
    const aborted =
      (err instanceof DOMException && err.name === "AbortError") ||
      (err instanceof Error && err.name === "AbortError");
    if (aborted) throw new AnthropicTimeoutError();
    throw err;
  } finally {
    clearTimeout(timer);
  }
}
