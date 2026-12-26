import { useState } from 'react';
import { Flame } from 'lucide-react';

interface FoodImageProps {
  src: string;
  alt: string;
  className?: string;
}

export function FoodImage({ src, alt, className = '' }: FoodImageProps) {
  const [failed, setFailed] = useState(false);

  if (failed || !src) {
    return (
      <div
        className={`flex flex-col items-center justify-center bg-gradient-to-br from-[#D62828]/15 via-[#FAF3E0] to-[#FF6347]/20 dark:from-[#D62828]/25 dark:via-[#161616] dark:to-[#0D0D0D] text-[#D62828] ${className}`}
        role="img"
        aria-label={alt}
      >
        <Flame className="w-8 h-8 mb-1 opacity-75" />
        <span className="text-xs font-semibold text-[#0D0D0D]/70 dark:text-[#FAF3E0]/75 px-2 text-center truncate max-w-full">
          {alt}
        </span>
      </div>
    );
  }

  return (
    <img
      src={src}
      alt={alt}
      referrerPolicy="no-referrer"
      onError={() => setFailed(true)}
      className={className}
      loading="lazy"
    />
  );
}
