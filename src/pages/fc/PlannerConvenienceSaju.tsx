import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { PlannerTopBar, PlannerPageHeader, FcSelect } from '../../components/fc';
import { plannerApi, type SajuPublicContext } from '../../api/100_planner';
import type { SajuResult } from '../../types/insurance_report';

const HOUR_OPTIONS = [
  { value: '모름', label: '모름' },
  ...Array.from({ length: 24 }, (_, i) => ({ value: String(i), label: `${String(i).padStart(2, '0')}시` })),
];

export default function PlannerConvenienceSaju() {
  const navigate = useNavigate();
  const [name, setName] = useState('');
  const [gender, setGender] = useState<'남' | '여'>('남');
  const [birth, setBirth] = useState('');
  const [calendar, setCalendar] = useState<'양력' | '음력'>('양력');
  const [hour, setHour] = useState('모름');
  const [minute, setMinute] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [result, setResult] = useState<SajuResult | null>(null);

  const canRun = !!name.trim() && !!birth && !loading;

  const run = async () => {
    setError('');
    setResult(null);
    setLoading(true);
    try {
      const ctx: SajuPublicContext = {
        customer: {
          name: name.trim(),
          gender,
          birthDate: birth.replace(/-/g, ''),
          calendarType: calendar,
          birthHour: hour === '모름' ? null : Number(hour),
          birthMinute: minute === '' ? null : Number(minute),
        },
        metrics: [], smokingDesc: '', ownDiseases: [], familyHistory: [],
        topDiseases: [], topCancers: [], topGaps: [], bioAgeDesc: '미산출',
      };
      const res = await plannerApi.saju.compute(ctx);
      if (!res.data) {
        setError('사주 풀이 생성에 실패했습니다. 잠시 후 다시 시도해주세요.');
        return;
      }
      setResult(res.data);
    } catch (e: any) {
      setError(e?.response?.data?.message || '사주 풀이 중 오류가 발생했습니다.');
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="fcsaju-page">
      <PlannerTopBar
        breadcrumb={[{ label: '편의 기능' }, { label: '사주풀이' }]}
        onCartClick={() => navigate('/planner/cart')}
        onNotificationClick={() => navigate('/planner/notice')}
      />
      <div className="fcsaju-content">
        <PlannerPageHeader
          title="사주풀이"
          subtitle="이름·생년월일·태어난 시간을 입력하면 AI가 사주를 풀이해 드립니다."
        />

        <div className="fcsaju-form-card">
          <div className="fcsaju-form-grid">
            <Field label="이름">
              <input className="fcsaju-input" type="text" value={name} onChange={(e) => setName(e.target.value)} placeholder="예: 홍길동" />
            </Field>
            <Field label="성별">
              <div className="fcsaju-seg">
                <button type="button" className={`fcsaju-seg-btn${gender === '남' ? ' active' : ''}`} onClick={() => setGender('남')}>남</button>
                <button type="button" className={`fcsaju-seg-btn${gender === '여' ? ' active' : ''}`} onClick={() => setGender('여')}>여</button>
              </div>
            </Field>
            <Field label="생년월일">
              <input className="fcsaju-input" type="date" value={birth} onChange={(e) => setBirth(e.target.value)} max="9999-12-31" />
            </Field>
            <Field label="양력 / 음력">
              <div className="fcsaju-seg">
                <button type="button" className={`fcsaju-seg-btn${calendar === '양력' ? ' active' : ''}`} onClick={() => setCalendar('양력')}>양력</button>
                <button type="button" className={`fcsaju-seg-btn${calendar === '음력' ? ' active' : ''}`} onClick={() => setCalendar('음력')}>음력</button>
              </div>
            </Field>
            <Field label="태어난 시">
              <FcSelect value={hour} onChange={setHour} options={HOUR_OPTIONS} />
            </Field>
            <Field label="태어난 분">
              <input className="fcsaju-input" type="number" inputMode="numeric" min={0} max={59} value={minute} onChange={(e) => setMinute(e.target.value)} placeholder="모르면 비움" />
            </Field>
          </div>
          <button className="fcsaju-run" disabled={!canRun} onClick={run}>
            {loading ? 'AI가 사주를 풀이 중...' : '사주 풀이'}
          </button>
          {loading && <p className="fcsaju-note">사주를 풀이하고 있어요. 약 30~40초 정도 걸려요.</p>}
          {error && <div className="fcsaju-error">{error}</div>}
        </div>

        {result && <SajuResultView r={result} />}
      </div>
    </div>
  );
}

function SajuResultView({ r }: { r: SajuResult }) {
  return (
    <div className="fcsaju-result">
      {/* 종합분석 */}
      {r.overall && <Section title="종합분석"><p className="fcsaju-p">{r.overall}</p></Section>}

      {/* 분야별 운세 */}
      {r.fortunes && (
        <Section title="분야별 운세">
          <div className="fcsaju-grid2">
            <FortuneCard label="건강운" text={r.fortunes.health} />
            <FortuneCard label="금전운" text={r.fortunes.wealth} />
            <FortuneCard label="가족운" text={r.fortunes.family} />
            <FortuneCard label="커리어운" text={r.fortunes.career} />
            {r.fortunes.love && <FortuneCard label="연애/결혼운" text={r.fortunes.love} />}
          </div>
        </Section>
      )}
    </div>
  );
}

function Section({ title, children }: { title: string; children: React.ReactNode }) {
  return (
    <div className="fcsaju-section">
      <h2 className="fcsaju-section-title">{title}</h2>
      {children}
    </div>
  );
}

function Field({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <label className="fcsaju-field">
      <span className="fcsaju-field-label">{label}</span>
      {children}
    </label>
  );
}

function FortuneCard({ label, text }: { label: string; text: string }) {
  return (
    <div className="fcsaju-fortune">
      <div className="fcsaju-fortune-label">{label}</div>
      <p className="fcsaju-elem-desc">{text}</p>
    </div>
  );
}
