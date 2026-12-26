import { useEffect, useRef, useState } from 'react';
import { Loader2, RotateCcw, Send, Sparkles, X } from 'lucide-react';
import { useApp } from '../context/AppContext';

const QUICK_PROMPTS = [
  'اقترح لي وجبة حارة مع شيك',
  'أقوى كوبون خصم متاح؟',
  'وجبة خالية من البيض',
  'أعد طلب آخر وجبة',
];

export function AiChatbotPanel() {
  const {
    isAiChatOpen,
    setAiChatOpen,
    chatMessages,
    aiLoading,
    sendAiMessage,
    executeActionChip,
    clearChat,
  } = useApp();

  const [input, setInput] = useState('');
  const endRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [chatMessages, aiLoading, isAiChatOpen]);

  const handleSend = () => {
    const trimmed = input.trim();
    if (!trimmed || aiLoading) return;
    setInput('');
    sendAiMessage(trimmed);
  };

  if (!isAiChatOpen) return null;

  return (
    <div
      className="absolute inset-0 z-50 flex items-end bg-black/55 backdrop-blur-sm"
      onClick={() => setAiChatOpen(false)}
    >
      <div
        onClick={(e) => e.stopPropagation()}
        className="w-full h-[88%] rounded-t-[28px] bg-[#FAF3E0] dark:bg-[#141414] text-[#0D0D0D] dark:text-[#FAF3E0] shadow-2xl border-t border-white/10 flex flex-col overflow-hidden animate-r7-slide-up"
      >
        {/* Header */}
        <div className="bg-[#D62828] text-white">
          <div className="flex justify-center pt-2">
            <div className="w-10 h-1 rounded-full bg-white/40" />
          </div>
          <div className="px-4 py-3 flex items-center justify-between">
            <div className="flex items-center gap-2.5">
              <div className="w-9 h-9 rounded-xl bg-white text-[#D62828] flex items-center justify-center shadow-sm">
                <Sparkles className="w-4 h-4" />
              </div>
              <div>
                <h2 className="text-sm font-bold text-white">مساعد R7 الذكي</h2>
                <p className="text-[10px] text-white/85">عربي / English · متصل بالقائمة</p>
              </div>
            </div>
            <div className="flex items-center gap-1">
              <button
                onClick={clearChat}
                aria-label="محادثة جديدة"
                className="w-8 h-8 rounded-xl hover:bg-white/10 flex items-center justify-center cursor-pointer"
              >
                <RotateCcw className="w-4 h-4" />
              </button>
              <button
                onClick={() => setAiChatOpen(false)}
                aria-label="إغلاق"
                className="w-8 h-8 rounded-xl hover:bg-white/10 flex items-center justify-center cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>
          </div>
        </div>

        {/* Messages */}
        <div className="flex-1 overflow-y-auto p-3.5 space-y-2.5">
          {chatMessages.map((msg) => (
            <div key={msg.id} className="space-y-1.5">
              <div
                className={`p-3 rounded-2xl text-xs leading-relaxed max-w-[88%] ${
                  msg.role === 'user'
                    ? 'mr-auto bg-[#D62828] text-white rounded-tl-md'
                    : msg.isError
                    ? 'bg-[#D62828]/12 text-[#D62828] dark:text-[#FF6347] border border-[#D62828]/25'
                    : 'bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/8 dark:border-white/10 rounded-tr-md'
                }`}
              >
                <p>{msg.text}</p>
                <span className="block text-[9px] opacity-60 mt-1 tabular-nums">{msg.timestamp}</span>
              </div>

              {msg.actionChips && msg.actionChips.length > 0 && (
                <div className="flex flex-wrap gap-1.5 pr-1">
                  {msg.actionChips.map((chip) => (
                    <button
                      key={chip.id}
                      onClick={() => executeActionChip(chip)}
                      className="h-7 px-2.5 rounded-lg bg-white dark:bg-[#1E1E1E] border border-[#D62828]/35 text-[#D62828] dark:text-[#FF6347] text-[11px] font-bold hover:bg-[#D62828] hover:text-white transition-colors cursor-pointer"
                    >
                      {chip.labelAr}
                    </button>
                  ))}
                </div>
              )}
            </div>
          ))}

          {aiLoading && (
            <div className="inline-flex items-center gap-2 px-3 py-2 rounded-2xl bg-white dark:bg-[#1E1E1E] text-xs">
              <Loader2 className="w-3.5 h-3.5 animate-spin text-[#D62828]" />
              <span>جاري التحقق...</span>
            </div>
          )}
          <div ref={endRef} />
        </div>

        {/* Quick Prompts */}
        <div className="px-3 py-2 flex gap-1.5 overflow-x-auto no-scrollbar border-t border-[#0D0D0D]/6 dark:border-white/8">
          {QUICK_PROMPTS.map((q) => (
            <button
              key={q}
              onClick={() => sendAiMessage(q)}
              disabled={aiLoading}
              className="h-7 px-2.5 rounded-lg bg-white dark:bg-[#1E1E1E] border border-[#0D0D0D]/10 dark:border-white/10 text-[10px] font-semibold whitespace-nowrap shrink-0 cursor-pointer"
            >
              {q}
            </button>
          ))}
        </div>

        {/* Input */}
        <div className="p-3 bg-white dark:bg-[#161616] border-t border-[#0D0D0D]/10 dark:border-white/10 flex gap-2">
          <input
            value={input}
            onChange={(e) => setInput(e.target.value)}
            onKeyDown={(e) => e.key === 'Enter' && handleSend()}
            placeholder="اسأل عن وجبة أو كوبون..."
            className="flex-1 h-10 px-3 rounded-xl bg-[#FAF3E0]/70 dark:bg-[#242424] border border-[#0D0D0D]/10 dark:border-white/10 text-xs focus:outline-none focus:ring-2 focus:ring-[#D62828]"
          />
          <button
            onClick={handleSend}
            disabled={aiLoading || !input.trim()}
            aria-label="إرسال"
            className="h-10 w-10 rounded-xl bg-[#D62828] text-white flex items-center justify-center disabled:opacity-50 cursor-pointer"
          >
            <Send className="w-4 h-4" />
          </button>
        </div>
      </div>
    </div>
  );
}
