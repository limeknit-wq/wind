import { useState } from 'react';

const SLICE_COUNT = 15;

export default function SplashTest() {
  const [key, setKey] = useState(0);

  return (
    <div className="page-content">
      <div className="splash-wrap">
        <div className="splash-screen" key={key}>
          <div className="splash-stack">
            <span className="splash-text splash-warp">ROOT</span>
            {Array.from({ length: SLICE_COUNT }, (_, i) => (
              <span
                key={i}
                className={`splash-text splash-slice splash-s${i + 1}`}
                aria-hidden="true"
              >
                ROOT
              </span>
            ))}
          </div>
        </div>
        <button className="btn btn-primary" onClick={() => setKey(k => k + 1)}>새로고침</button>
      </div>
    </div>
  );
}
