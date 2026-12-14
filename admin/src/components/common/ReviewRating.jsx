import React from 'react';
import { Star } from 'lucide-react';

export default function ReviewRating({ rating, size = 'sm', showValue = true }) {
  const numericRating = Number(rating) || 0;
  const isLowRating = numericRating <= 2.0;

  const iconSizes = {
    xs: 'w-3 h-3',
    sm: 'w-4 h-4',
    md: 'w-5 h-5',
    lg: 'w-6 h-6',
  };

  const currentSize = iconSizes[size] || iconSizes.sm;

  return (
    <div className="flex items-center gap-1.5 shrink-0">
      <div className="flex items-center gap-0.5">
        {[1, 2, 3, 4, 5].map((star) => (
          <Star
            key={star}
            className={`${currentSize} ${
              star <= Math.round(numericRating)
                ? isLowRating
                  ? 'fill-danger text-danger'
                  : 'fill-warning text-warning'
                : 'fill-n200 text-n300'
            }`}
          />
        ))}
      </div>
      {showValue && (
        <span
          className={`text-xs font-bold ${
            isLowRating ? 'text-danger-dark' : 'text-n900'
          }`}
        >
          {numericRating.toFixed(1)}
        </span>
      )}
    </div>
  );
}
