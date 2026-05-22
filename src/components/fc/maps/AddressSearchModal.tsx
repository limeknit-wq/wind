import { useEffect, useRef, useState } from 'react';
import { addressApi, type AddressItem } from '../../../api/planner_maps';
import FcModal from '../FcModal';

interface Props {
  open: boolean;
  onClose: () => void;
  /** 사용자가 항목 선택 → 백엔드 geocode 호출로 좌표 부여까지 끝낸 결과 반환 */
  onSelect: (item: AddressItem) => void;
}

/**
 * 정부주소 API 검색 결과 모달.
 * 300ms debounce 후 자동 검색. 사용자가 항목 클릭 시 백엔드로 geocode 호출 → 좌표 포함 결과 onSelect 호출.
 */
export default function AddressSearchModal({ open, onClose, onSelect }: Props) {
  const [keyword, setKeyword] = useState('');
  const [items, setItems] = useState<AddressItem[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [geocoding, setGeocoding] = useState(false);
  const inputRef = useRef<HTMLInputElement | null>(null);
  const debounceRef = useRef<number | null>(null);

  useEffect(() => {
    if (open) {
      setKeyword('');
      setItems([]);
      setError(null);
      setTimeout(() => inputRef.current?.focus(), 50);
    }
  }, [open]);

  useEffect(() => {
    if (!open) return;
    if (!keyword.trim()) {
      setItems([]);
      setError(null);
      return;
    }
    if (debounceRef.current) window.clearTimeout(debounceRef.current);
    debounceRef.current = window.setTimeout(async () => {
      setLoading(true);
      setError(null);
      try {
        const res = await addressApi.search(keyword.trim());
        if (res.errorMessage) {
          setError(res.errorMessage);
          setItems([]);
        } else {
          setItems(res.items ?? []);
        }
      } catch (e: any) {
        setError(e?.message ?? '검색 실패');
        setItems([]);
      } finally {
        setLoading(false);
      }
    }, 300);
    return () => {
      if (debounceRef.current) window.clearTimeout(debounceRef.current);
    };
  }, [keyword, open]);

  async function handlePick(addr: AddressItem) {
    if (!addr.roadAddr) return;
    setGeocoding(true);
    setError(null);
    try {
      const withCoord = await addressApi.geocode(addr.roadAddr);
      if (withCoord.lat == null || withCoord.lng == null) {
        setError('좌표를 찾을 수 없습니다. 다른 주소를 선택해주세요.');
        return;
      }
      onSelect({
        ...addr,
        lng: withCoord.lng,
        lat: withCoord.lat,
        roadAddr: withCoord.roadAddr || addr.roadAddr,
      });
      onClose();
    } catch (e: any) {
      setError(e?.message ?? '좌표 변환 실패');
    } finally {
      setGeocoding(false);
    }
  }

  return (
    <FcModal open={open} onClose={onClose} title="주소 검색" className="addr-search-modal">
      <div style={bodyStyle}>
        <input
          ref={inputRef}
          className="addr-search-input"
          style={inputStyle}
          value={keyword}
          onChange={(e) => setKeyword(e.target.value)}
          placeholder="도로명, 건물명, 지번을 입력하세요"
        />
        <div style={hintStyle}>예: 강남구 테헤란로 152 / 강남파이낸스센터</div>

        {loading && <div style={statusStyle}>검색 중...</div>}
        {geocoding && <div style={statusStyle}>좌표 변환 중...</div>}
        {error && <div style={{ ...statusStyle, color: 'var(--color-danger)' }}>{error}</div>}

        <div style={listStyle}>
          {!loading && !error && items.length === 0 && keyword.trim() && (
            <div style={emptyStyle}>검색 결과가 없습니다.</div>
          )}
          {items.map((it, i) => (
            <button
              key={`${it.roadAddr}-${i}`}
              type="button"
              style={itemStyle}
              onClick={() => handlePick(it)}
              disabled={geocoding}
            >
              <div style={itemRoadStyle}>{it.roadAddr}</div>
              {it.jibunAddr && <div style={itemJibunStyle}>{it.jibunAddr}</div>}
              <div style={itemMetaStyle}>
                {it.zipNo && <span>우편번호 {it.zipNo}</span>}
                {it.bdNm && <span> · {it.bdNm}</span>}
              </div>
            </button>
          ))}
        </div>
      </div>
    </FcModal>
  );
}

const bodyStyle: React.CSSProperties = { display: 'flex', flexDirection: 'column', gap: 12, flex: 1, minHeight: 0 };
const inputStyle: React.CSSProperties = {
  height: 40, padding: '0 12px', fontSize: 14,
  background: 'var(--bg-input)', color: 'var(--text-primary)',
  border: '1px solid var(--border-input)', borderRadius: 6,
};
const hintStyle: React.CSSProperties = { fontSize: 12, color: 'var(--text-muted)' };
const statusStyle: React.CSSProperties = { fontSize: 13, color: 'var(--text-secondary)', padding: '4px 0' };
const listStyle: React.CSSProperties = { display: 'flex', flexDirection: 'column', gap: 6, overflow: 'auto', flex: 1 };
const itemStyle: React.CSSProperties = {
  textAlign: 'left', padding: '10px 12px', background: 'var(--bg-secondary)',
  border: '1px solid var(--border-primary)', borderRadius: 8, cursor: 'pointer',
};
const itemRoadStyle: React.CSSProperties = { fontSize: 14, fontWeight: 500, color: 'var(--text-primary)' };
const itemJibunStyle: React.CSSProperties = { fontSize: 12, color: 'var(--text-secondary)', marginTop: 2 };
const itemMetaStyle: React.CSSProperties = { fontSize: 11, color: 'var(--text-muted)', marginTop: 4 };
const emptyStyle: React.CSSProperties = { padding: '24px 0', textAlign: 'center', color: 'var(--text-muted)', fontSize: 14 };
