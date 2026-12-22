// When Claude's web_search tool runs, the response includes
// `web_search_tool_result` content blocks (search results actually returned
// to the model) alongside the text — previously discarded everywhere the
// tool is used, so the app asserted things like "verified with HR" or a
// specific coverage amount with no way for the user to see what was
// actually searched. Pulls every {url, title} out of a Claude Messages API
// response, deduped by URL, in the order Claude encountered them.
export function extractWebSources(content: any[]): { url: string; title: string }[] {
  if (!Array.isArray(content)) return [];
  const seen = new Set<string>();
  const sources: { url: string; title: string }[] = [];
  for (const block of content) {
    if (block?.type !== "web_search_tool_result") continue;
    const results = Array.isArray(block.content) ? block.content : [];
    for (const r of results) {
      const url = r?.url;
      if (typeof url !== "string" || seen.has(url)) continue;
      // Never surface levels.fyi (or its cache) as a source — product rule:
      // we do not link users to levels, only to official benefits pages/PDFs.
      if (/levels\.fyi/i.test(url)) continue;
      seen.add(url);
      sources.push({ url, title: typeof r?.title === "string" && r.title.trim() ? r.title.trim() : url });
    }
  }
  return sources;
}
