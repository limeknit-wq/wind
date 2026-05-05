import { View, Text } from '@react-pdf/renderer';
import { COLORS, FONT } from '../tokens';

/**
 * 동년배 비교 바 (PDF p18 외래/입원 일수 형식).
 * 회색 큰 막대 (동년배) 위에 색 작은 막대 (본인) 겹쳐 표시.
 */

interface Props {
  label: string;          // "내년도", "10년 누적", "생애 누적"
  selfValue: number;
  peerValue: number;
  /** 단위 표기 (예: "16일", "1,408,591원") */
  selfFormat?: (v: number) => string;
  peerFormat?: (v: number) => string;
  selfColor?: string;
  /** 막대 너비 기준 max 값. 자동: max(self, peer) × 1.1 */
  max?: number;
  width?: number;
}

export function PeerCompareBar({
  label, selfValue, peerValue,
  selfFormat = (v) => v.toLocaleString('en-US'),
  peerFormat,
  selfColor = '#3DB3F0',
  max,
  width = 280,
}: Props) {
  const peerFmt = peerFormat ?? selfFormat;
  const peakValue = max ?? Math.max(selfValue, peerValue) * 1.1;
  const selfPct = peakValue > 0 ? (selfValue / peakValue) * 100 : 0;
  const peerPct = peakValue > 0 ? (peerValue / peakValue) * 100 : 0;

  return (
    <View style={{ width, marginBottom: 8 }}>
      {/* 라벨 */}
      <View style={{ flexDirection: 'row', alignItems: 'baseline', marginBottom: 3 }}>
        <Text style={{ fontSize: 9, color: COLORS.textSecondary, fontWeight: FONT.weight.semibold, width: 60 }}>
          {label}
        </Text>
        <Text style={{ fontSize: 8, color: COLORS.textMuted, marginLeft: 8 }}>
          동년배 평균 {peerFmt(peerValue)}
        </Text>
      </View>
      {/* 막대 */}
      <View style={{ position: 'relative', height: 22, width: '100%' }}>
        {/* 동년배 (회색 큰) */}
        <View style={{
          position: 'absolute', top: 4, left: 0, height: 14,
          width: `${peerPct}%`,
          backgroundColor: COLORS.borderDark,
          borderRadius: 7,
        }} />
        {/* 본인 (색 작은) */}
        <View style={{
          position: 'absolute', top: 6, left: 0, height: 10,
          width: `${selfPct}%`,
          backgroundColor: selfColor,
          borderRadius: 5,
        }} />
        {/* 본인 값 우측 */}
        <Text style={{
          position: 'absolute', top: 5, left: `${selfPct + 1}%`,
          fontSize: 9, color: COLORS.text, fontWeight: FONT.weight.bold,
        }}>
          {selfFormat(selfValue)}
        </Text>
      </View>
    </View>
  );
}
