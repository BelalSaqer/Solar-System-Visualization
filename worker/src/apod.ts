/** One of NASA's Astronomy Pictures of the Day: the texts, without HTML. */
export interface ApodTexts {
  /** The day it was published for, like 2026-12-19. */
  date: string;
  title: string;
  explanation: string;
}

/**
 * How many of NASA's newest entries can be translated. The app shows the first
 * one; one left open overnight still shows an older one. All 11,500 entries are
 * not allowed, because translating them would use up the free allowance.
 */
export const NEWEST_ENTRIES = 3;

/** The list the app reads too: see lib/services/apod_service.dart. */
const LIST = `https://science.nasa.gov/wp-json/wp/v2/apod-basic?per_page=${NEWEST_ENTRIES}&_fields=date,title,explanation`;
const TIMEOUT_MS = 10_000;

/** Returns NASA's newest entries. Throws if NASA can't be reached or sends something else. */
export async function fetchNewestApods(): Promise<ApodTexts[]> {
  const response = await fetch(LIST, { signal: AbortSignal.timeout(TIMEOUT_MS) });
  if (!response.ok) throw new Error(`NASA answered ${response.status}`);
  const list: unknown = await response.json();
  if (!Array.isArray(list)) throw new Error("NASA sent no list");

  return (list as Record<string, unknown>[]).slice(0, NEWEST_ENTRIES).flatMap((entry) => {
    const { date, title, explanation } = entry ?? {};
    if (typeof date !== "string" || typeof title !== "string" || typeof explanation !== "string") return [];
    const texts = {
      date: date.slice(0, 10),
      title: plainTextFromHtml(title).replace(/\s+/g, " "),
      explanation: cleanExplanation(explanation),
    };
    return texts.title === "" || texts.explanation === "" ? [] : [texts];
  });
}

/** The same text that the app shows: keep in step with `cleanExplanation` in lib/models/apod_entry.dart. */
export function cleanExplanation(html: string): string {
  return plainTextFromHtml(html)
    .replace(/^Explanation:\s*/, "")
    .replace(/^Tomorrow(['’]s \w+)?\s*:.*$/gm, "")
    .replace(/^APOD['’]s main NASA site\b.*$/gm, "")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

function plainTextFromHtml(html: string): string {
  const withoutTags = html
    .replace(/\s+/g, " ")
    .replace(/<br\b[^>]*>/gi, "\n")
    .replace(/<\/?(p|div|ul|ol)\b[^>]*>/gi, "\n\n")
    .replace(/<\/li>/gi, "\n")
    .replace(/<\/?[a-z][^>]*>|<!--.*?-->/gi, "");
  // Decoded last, so an escaped "&lt;b&gt;" stays text instead of becoming a tag.
  return decodeEntities(withoutTags)
    .replace(/ {2,}/g, " ")
    .replace(/ ?\n ?/g, "\n")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

const NAMED_ENTITIES = new Map([
  ["amp", "&"],
  ["lt", "<"],
  ["gt", ">"],
  ["quot", '"'],
  ["apos", "'"],
  ["nbsp", " "],
  ["lsquo", "‘"],
  ["rsquo", "’"],
  ["ldquo", "“"],
  ["rdquo", "”"],
  ["ndash", "–"],
  ["mdash", "—"],
  ["hellip", "…"],
  ["deg", "°"],
  ["times", "×"],
  ["copy", "©"],
]);

/** Leaves anything it doesn't know unchanged. */
function decodeEntities(text: string): string {
  return text.replace(
    /&(?:#x([0-9a-f]{1,6})|#([0-9]{1,7})|([a-z]+));/gi,
    (entity, hex?: string, decimal?: string, name?: string) => {
      if (name !== undefined) return NAMED_ENTITIES.get(name) ?? entity;
      const code = hex !== undefined ? parseInt(hex, 16) : parseInt(decimal ?? "", 10);
      if (code === 0xa0) return " ";
      const isCharacter = code >= 0x20 && code <= 0x10ffff && (code < 0xd800 || code > 0xdfff);
      return isCharacter ? String.fromCodePoint(code) : entity;
    },
  );
}
