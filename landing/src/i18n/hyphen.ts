import type { Lang } from ".";

/**
 * Justified text on a phone needs words that can break, and browsers have no Indonesian hyphenation.
 * This marks safe breaks between two consonants (ter-tutup) and after an open syllable (meme-riksa) with soft hyphens.
 * English uses the browser's own rules.
 */
export function soft(text: string, lang: Lang): string {
  if (lang !== "id") return text;
  return text.replace(/\p{L}{7,}/gu, (word) =>
    word
      .replace(/([aiueo](?:ng|n(?![gy])|[bcdfghjklmprst]))(?=[bcdfghjklmprstwy][aiueo]|n[aiueo])/g, "$1\u00ad")
      .replace(/([aiueo])(?=[bcdfghjklmprstw][aiueo]|n[aiueo])/g, "$1\u00ad")
      // Keep at least three letters on both sides.
      .replace(/^(.{1,2})\u00ad/, "$1")
      .replace(/\u00ad(.{1,2})$/, "$1"),
  );
}
