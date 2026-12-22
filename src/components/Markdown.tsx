import { redactSensitive } from "@/lib/redact";

// Lightweight markdown renderer styled to match the app — headings, bold,
// bullet/numbered lists, and paragraphs. No external dependency. All text is
// run through SSN/EIN redaction before display.
function inline(text: string): React.ReactNode {
  const safe = redactSensitive(text);
  // Split on **bold** and `code`, keep delimiters.
  const parts = safe.split(/(\*\*[^*]+\*\*|`[^`]+`)/g);
  return parts.map((p, i) => {
    if (/^\*\*[^*]+\*\*$/.test(p)) return <strong key={i} className="text-foreground font-semibold">{p.slice(2, -2)}</strong>;
    if (/^`[^`]+`$/.test(p)) return <code key={i} className="text-accent">{p.slice(1, -1)}</code>;
    return <span key={i}>{p}</span>;
  });
}

export function Markdown({ children, className = "" }: { children: string; className?: string }) {
  const lines = children.replace(/\r/g, "").split("\n");
  const blocks: React.ReactNode[] = [];
  let list: { ordered: boolean; items: string[] } | null = null;

  const flushList = (key: number) => {
    if (!list) return;
    const Tag = list.ordered ? "ol" : "ul";
    blocks.push(
      <Tag key={`l${key}`} className={`${list.ordered ? "list-decimal" : "list-disc"} pl-5 space-y-1 my-2 text-sm text-muted-foreground`}>
        {list.items.map((it, i) => <li key={i}>{inline(it)}</li>)}
      </Tag>,
    );
    list = null;
  };

  lines.forEach((raw, idx) => {
    const line = raw.trimEnd();
    const h = line.match(/^(#{1,4})\s+(.*)$/);
    const bullet = line.match(/^\s*[-*]\s+(.*)$/);
    const num = line.match(/^\s*\d+[.)]\s+(.*)$/);

    if (h) {
      flushList(idx);
      const size = h[1].length <= 2 ? "text-base" : "text-sm";
      blocks.push(<p key={idx} className={`font-display font-semibold text-foreground ${size} mt-3 mb-1`}>{inline(h[2])}</p>);
    } else if (bullet) {
      if (!list || list.ordered) { flushList(idx); list = { ordered: false, items: [] }; }
      list.items.push(bullet[1]);
    } else if (num) {
      if (!list || !list.ordered) { flushList(idx); list = { ordered: true, items: [] }; }
      list.items.push(num[1]);
    } else if (line.trim() === "") {
      flushList(idx);
    } else {
      flushList(idx);
      blocks.push(<p key={idx} className="text-sm text-muted-foreground leading-relaxed my-1.5">{inline(line)}</p>);
    }
  });
  flushList(lines.length);

  return <div className={className}>{blocks}</div>;
}
