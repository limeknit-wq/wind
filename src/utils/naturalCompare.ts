/** 숫자가 포함된 문자열을 자연 정렬 (씨제이1본부 < 씨제이2본부 < 씨제이11본부) */
export function naturalCompare(a: string, b: string): number {
  let i = 0, j = 0;
  while (i < a.length && j < b.length) {
    const ca = a.charCodeAt(i), cb = b.charCodeAt(j);
    if (ca >= 48 && ca <= 57 && cb >= 48 && cb <= 57) {
      let numA = 0, numB = 0;
      while (i < a.length && a.charCodeAt(i) >= 48 && a.charCodeAt(i) <= 57) {
        numA = numA * 10 + (a.charCodeAt(i) - 48); i++;
      }
      while (j < b.length && b.charCodeAt(j) >= 48 && b.charCodeAt(j) <= 57) {
        numB = numB * 10 + (b.charCodeAt(j) - 48); j++;
      }
      if (numA !== numB) return numA - numB;
    } else {
      if (ca !== cb) return ca - cb;
      i++; j++;
    }
  }
  return a.length - b.length;
}
