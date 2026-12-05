import React, { useState, useRef, useEffect, useCallback } from 'react';
import { Sparkles, Search, X, TrendingUp, Clock, Loader2 } from 'lucide-react';
import { aiSearch } from '../../services/aiService';
import { useNavigate } from 'react-router-dom';

export default function AISearchBar({ placeholder = 'AI Search — services, workers, categories...' }) {
  const [query, setQuery] = useState('');
  const [suggestions, setSuggestions] = useState([]);
  const [trending, setTrending] = useState([]);
  const [results, setResults] = useState(null);
  const [isSearching, setIsSearching] = useState(false);
  const [isLoadingSugg, setIsLoadingSugg] = useState(false);
  const [isFocused, setIsFocused] = useState(false);
  const debounceRef = useRef(null);
  const inputRef = useRef(null);
  const panelRef = useRef(null);

  // Load trending on mount
  useEffect(() => {
    aiSearch.trending()
      .then((data) => setTrending(Array.isArray(data) ? data.slice(0, 5) : []))
      .catch(() => {});
  }, []);

  // ⌘K / Ctrl+K focuses the search from anywhere
  useEffect(() => {
    const onKey = (e) => {
      if ((e.metaKey || e.ctrlKey) && e.key.toLowerCase() === 'k') {
        e.preventDefault();
        inputRef.current?.focus();
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, []);

  // Click outside to close
  useEffect(() => {
    const handler = (e) => {
      if (panelRef.current && !panelRef.current.contains(e.target)) {
        setIsFocused(false);
      }
    };
    document.addEventListener('mousedown', handler);
    return () => document.removeEventListener('mousedown', handler);
  }, []);

  const fetchSuggestions = useCallback(async (q) => {
    if (q.length < 2) { setSuggestions([]); return; }
    setIsLoadingSugg(true);
    try {
      const data = await aiSearch.suggestions(q);
      setSuggestions(Array.isArray(data) ? data.slice(0, 6) : []);
    } catch { setSuggestions([]); }
    finally { setIsLoadingSugg(false); }
  }, []);

  const handleInputChange = (e) => {
    const val = e.target.value;
    setQuery(val);
    setResults(null);
    clearTimeout(debounceRef.current);
    debounceRef.current = setTimeout(() => fetchSuggestions(val), 300);
  };

  const handleSearch = async (q = query) => {
    const trimmed = q.trim();
    if (!trimmed) return;
    setQuery(trimmed);
    setIsSearching(true);
    setSuggestions([]);
    try {
      const data = await aiSearch.query({ query: trimmed, page: 1, page_size: 8 });
      setResults(data);
    } catch { setResults({ results: [], total: 0 }); }
    finally { setIsSearching(false); }
  };

  const handleKeyDown = (e) => {
    if (e.key === 'Enter') handleSearch();
    if (e.key === 'Escape') { setIsFocused(false); inputRef.current?.blur(); }
  };

  const handleClear = () => {
    setQuery('');
    setSuggestions([]);
    setResults(null);
    inputRef.current?.focus();
  };

  const showDropdown = isFocused && (suggestions.length > 0 || trending.length > 0 || results);

  const getTypeIcon = (type) => {
    if (type === 'trending') return <TrendingUp className="w-3 h-3 text-warning" />;
    if (type === 'recent') return <Clock className="w-3 h-3 text-n400" />;
    return <Sparkles className="w-3 h-3 text-ai" />;
  };

  return (
    <div className="relative w-full" ref={panelRef}>
      {/* Input */}
      <div className={`flex items-center gap-2 bg-n50 border rounded-xl px-3 py-2 transition-all ${
        isFocused ? 'border-ai ring-2 ring-ai/15 bg-white shadow-sm' : 'border-n200'
      }`}>
        {isSearching
          ? <Loader2 className="w-4 h-4 text-ai animate-spin shrink-0" />
          : <Sparkles className={`w-4 h-4 shrink-0 transition-colors ${isFocused ? 'text-ai' : 'text-n400'}`} />
        }
        <input
          ref={inputRef}
          type="text"
          value={query}
          onChange={handleInputChange}
          onFocus={() => setIsFocused(true)}
          onKeyDown={handleKeyDown}
          placeholder={placeholder}
          className="flex-1 text-xs text-n900 placeholder-n400 bg-transparent outline-none font-medium"
        />
        {!query && !isFocused && (
          <kbd className="hidden lg:inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded-md border border-n200 bg-white text-[11px] font-semibold text-n500">
            ⌘K
          </kbd>
        )}
        {query && (
          <button onClick={handleClear} className="text-n400 hover:text-n600 transition-colors">
            <X className="w-3.5 h-3.5" />
          </button>
        )}
        <button
          onClick={() => handleSearch()}
          className="px-2.5 py-1 rounded-lg bg-ai text-white text-[11px] font-bold hover:bg-ai-dark transition-colors"
        >
          Search
        </button>
      </div>

      {/* Dropdown Panel */}
      {showDropdown && (
        <div className="absolute top-full mt-1.5 w-full bg-white rounded-xl border border-n200 shadow-lift z-50 overflow-hidden animate-in fade-in slide-in-from-top-2 duration-150">
          {/* AI Badge */}
          <div className="flex items-center gap-1.5 px-3 py-2 border-b border-n100 bg-n50">
            <Sparkles className="w-3 h-3 text-ai" />
            <span className="text-[11px] font-bold text-ai">AI-Powered Intelligent Search</span>
          </div>

          {/* Suggestions */}
          {suggestions.length > 0 && (
            <div className="py-1">
              <p className="px-3 py-1 text-[11px] font-bold text-n400">Suggestions</p>
              {isLoadingSugg && (
                <div className="px-3 py-2 flex items-center gap-2">
                  <Loader2 className="w-3 h-3 text-ai animate-spin" />
                  <span className="text-[11px] text-n400">Loading...</span>
                </div>
              )}
              {suggestions.map((s, i) => (
                <button
                  key={i}
                  onClick={() => handleSearch(s.suggestion || s)}
                  className="w-full flex items-center gap-2.5 px-3 py-2 hover:bg-n50 transition-colors text-left"
                >
                  {getTypeIcon(s.type)}
                  <span className="text-[11px] text-n900 font-medium">{s.suggestion || s}</span>
                  {s.type && (
                    <span className="ml-auto text-[11px] text-n400 capitalize">{s.type}</span>
                  )}
                </button>
              ))}
            </div>
          )}

          {/* Trending (when no query) */}
          {!query && trending.length > 0 && (
            <div className="py-1 border-t border-n100">
              <p className="px-3 py-1 text-[11px] font-bold text-n400">Trending Searches</p>
              <div className="flex flex-wrap gap-1.5 px-3 pb-2">
                {trending.map((t, i) => (
                  <button
                    key={i}
                    onClick={() => handleSearch(t)}
                    className="flex items-center gap-1 px-2.5 py-1 rounded-full bg-warning-surface text-warning-deep text-[11px] font-semibold hover:bg-warning-border transition-colors"
                  >
                    <TrendingUp className="w-2.5 h-2.5" />
                    {t}
                  </button>
                ))}
              </div>
            </div>
          )}

          {/* Results */}
          {results && (
            <div className="border-t border-n100">
              <div className="flex items-center justify-between px-3 py-1.5">
                <p className="text-[11px] font-bold text-n400">Results</p>
                <p className="text-[11px] text-n400">{results.total} found</p>
              </div>
              {results.results?.length === 0 && (
                <p className="px-3 py-3 text-[11px] text-n400 text-center">No results found for "{query}"</p>
              )}
              {results.results?.slice(0, 5).map((item, i) => (
                <div key={i} className="flex items-start gap-2.5 px-3 py-2 hover:bg-n50 transition-colors border-t border-n100/50 cursor-pointer">
                  <div className={`p-1.5 rounded-lg shrink-0 ${item.item_type === 'worker' ? 'bg-success-surface' : 'bg-primary-surface'}`}>
                    <Search className={`w-3 h-3 ${item.item_type === 'worker' ? 'text-success' : 'text-primary'}`} />
                  </div>
                  <div className="flex-1 min-w-0">
                    <div className="flex items-center gap-1.5">
                      <p className="text-[11px] font-bold text-n900 truncate">{item.title}</p>
                      <span className={`text-[8px] font-bold px-1.5 py-0.5 rounded-full capitalize shrink-0 ${
                        item.item_type === 'worker' ? 'bg-success-surface text-success' : 'bg-primary-surface text-primary'
                      }`}>{item.item_type}</span>
                    </div>
                    {item.reasons?.[0] && (
                      <p className="text-[11px] text-n500 mt-0.5 truncate">{item.reasons[0]}</p>
                    )}
                  </div>
                  <span className="text-[11px] font-bold text-ai shrink-0">
                    {Math.round(item.relevance_score * 100)}%
                  </span>
                </div>
              ))}
            </div>
          )}
        </div>
      )}
    </div>
  );
}
