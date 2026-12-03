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

export function MarkdownBlock({ content }: { content: string }) {
  const lines = (content || '').replace(/\\n/g, '\n').split('\n');
  return (
    <div className="space-y-2 text-[15px] leading-relaxed text-slate-700">
      {lines.map((raw, i) => {
        const line = raw.trim();
        if (!line) return <div key={i} className="h-1" />;
        if (line.startsWith('#### ')) {
          return (
            <h4 key={i} className="pt-2 text-base font-bold text-slate-900">
              {renderInline(line.slice(5))}
            </h4>
          );
        }
        if (line.startsWith('### ')) {
          return (
            <h3 key={i} className="pt-2 text-lg font-bold text-blue-950">
              {renderInline(line.slice(4))}
            </h3>
          );
        }
        if (line.startsWith('- ') || line.startsWith('• ')) {
          return (
            <div key={i} className="flex items-start gap-2 pl-1">
              <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-blue-600" />
              <div>{renderInline(line.slice(2))}</div>
            </div>
          );
        }
        if (/^\d+\.\s/.test(line)) {
          const [num, ...rest] = line.split(/\.\s+/);
          return (
            <div key={i} className="flex items-start gap-2 pl-1">
              <span className="mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded-full bg-blue-100 text-xs font-bold text-blue-800">
                {num}
              </span>
              <div>{renderInline(rest.join('. '))}</div>
            </div>
          );
        }
        return <p key={i}>{renderInline(line)}</p>;
      })}
    </div>
  );
}
