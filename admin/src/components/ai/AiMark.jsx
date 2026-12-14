import React from 'react';
import { Sparkles } from 'lucide-react';

/** Clean assistant mark — solid neutral disc + sparkles (replaces the robot-with-circuits PNG). */
export default function AiMark({ className = '' }) {
  return (
    <span className={`w-full h-full grid place-items-center bg-n900 text-white ${className}`}>
      <Sparkles className="w-1/2 h-1/2" strokeWidth={2.2} />
    </span>
  );
}
