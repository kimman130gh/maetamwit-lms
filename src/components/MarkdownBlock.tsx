import React from 'react';

function renderInline(text: string): React.ReactNode[] {
  const parts = text.split(/(\*\*[^*]+\*\*|`[^`]+`)/g);
  return parts.map((part, idx) => {
    if (part.startsWith('**') && part.endsWith('**')) {
      return (
        <strong key={idx} className="font-semibold text-slate-900">
          {part.slice(2, -2)}
        </strong>
      );
    }
    if (part.startsWith('`') && part.endsWith('`')) {
      return (
        <code
          key={idx}
          className="rounded bg-slate-100 px-1.5 py-0.5 text-[0.9em] font-mono text-blue-800"
        >
          {part.slice(1, -1)}
        </code>
      );
    }
    return <React.Fragment key={idx}>{part}</React.Fragment>;
  });
}

function parseTableRow(line: string): string[] {
  return line
    .trim()
    .replace(/^\|/, '')
    .replace(/\|$/, '')
    .split('|')
    .map((c) => c.trim());
}

function isTableSeparator(line: string): boolean {
  return /^\|?(\s*:?-+:?\s*\|)+\s*:?-+:?\s*\|?$/.test(line.trim());
}

export function MarkdownBlock({ content }: { content: string }) {
  const lines = (content || '').replace(/\\n/g, '\n').split('\n');
  const blocks: React.ReactNode[] = [];

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i].trim();
    if (!line) {
      blocks.push(<div key={`sp-${i}`} className="h-1" />);
      continue;
    }

    // Markdown Table block
    if (line.startsWith('|') && i + 1 < lines.length && isTableSeparator(lines[i + 1])) {
      const headers = parseTableRow(line);
      const rows: string[][] = [];
      i += 2; // skip header & separator
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        rows.push(parseTableRow(lines[i]));
        i++;
      }
      i--; // outer loop will increment
      blocks.push(
        <div key={`tbl-${i}`} className="my-3 overflow-x-auto rounded-xl border border-slate-200 shadow-2xs">
          <table className="w-full text-left text-xs sm:text-sm">
            <thead className="bg-blue-50 text-blue-950 font-bold">
              <tr>
                {headers.map((h, hIdx) => (
                  <th key={hIdx} className="border-b border-blue-100 px-3 py-2">
                    {renderInline(h)}
                  </th>
                ))}
              </tr>
            </thead>
            <tbody className="divide-y divide-slate-100 bg-white">
              {rows.map((r, rIdx) => (
                <tr key={rIdx} className={rIdx % 2 === 1 ? 'bg-slate-50/70' : ''}>
                  {headers.map((_, cIdx) => (
                    <td key={cIdx} className="px-3 py-2 text-slate-700 align-top">
                      {renderInline(r[cIdx] || '')}
                    </td>
                  ))}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      );
      continue;
    }

    // Callout / Tip block
    if (line.startsWith('> ')) {
      blocks.push(
        <div
          key={`qt-${i}`}
          className="my-2 rounded-xl border-l-4 border-indigo-500 bg-indigo-50/70 px-3.5 py-2.5 text-sm text-indigo-950"
        >
          {renderInline(line.slice(2))}
        </div>
      );
      continue;
    }

    if (line.startsWith('#### ')) {
      blocks.push(
        <h4 key={i} className="pt-2 text-base font-bold text-slate-900">
          {renderInline(line.slice(5))}
        </h4>
      );
      continue;
    }
    if (line.startsWith('### ')) {
      blocks.push(
        <h3 key={i} className="pt-2 text-lg font-bold text-blue-950">
          {renderInline(line.slice(4))}
        </h3>
      );
      continue;
    }
    if (line.startsWith('- ') || line.startsWith('• ')) {
      blocks.push(
        <div key={i} className="flex items-start gap-2 pl-1">
          <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-blue-600" />
          <div>{renderInline(line.slice(2))}</div>
        </div>
      );
      continue;
    }
    if (/^\d+\.\s/.test(line)) {
      const [num, ...rest] = line.split(/\.\s+/);
      blocks.push(
        <div key={i} className="flex items-start gap-2 pl-1">
          <span className="mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-blue-100 text-xs font-bold text-blue-800">
            {num}
          </span>
          <div>{renderInline(rest.join('. '))}</div>
        </div>
      );
      continue;
    }
    blocks.push(<p key={i}>{renderInline(line)}</p>);
  }

  return <div className="space-y-2 text-[15px] leading-relaxed text-slate-700">{blocks}</div>;
}
