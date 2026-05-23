import { createContext, useContext, useState, useCallback } from 'react';
import { authApi } from '../api/auth';

export interface UserInfo {
  idUser: string;
  noEmp: string;
  name: string;
  authority: string;
  admin: boolean;
  position: string;
}

// FC 테스트 계정 표시명 매핑.
// 사원마스터에 한글성명 컬럼이 없어서 임시로 프론트에서 처리 (이후 백엔드 lookup으로 교체 예정).
const FC_DISPLAY_NAMES: Record<string, string> = {
  'fc-admin': 'FC 관리자',
  'fc-test1': 'FC 테스트계정01',
  'fc-test2': 'FC 테스트계정02',
  'fc-test3': 'FC 테스트계정03',
};

function applyDisplayName(user: UserInfo): UserInfo {
  const override = FC_DISPLAY_NAMES[user.idUser];
  return override ? { ...user, name: override } : user;
}

interface AuthContextValue {
  isLoggedIn: boolean;
  user: UserInfo | null;
  token: string | null;
  login: (id: string, password: string) => Promise<string | null>;
  logout: () => void;
}

const AuthContext = createContext<AuthContextValue>({
  isLoggedIn: false,
  user: null,
  token: null,
  login: async () => null,
  logout: () => {},
});

function loadSession(): { token: string; user: UserInfo } | null {
  const token = localStorage.getItem('token');
  const userJson = localStorage.getItem('user');
  if (token && userJson) {
    try {
      const parsed = JSON.parse(userJson) as UserInfo;
      return { token, user: applyDisplayName(parsed) };
    } catch {
      return null;
    }
  }
  return null;
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [session, setSession] = useState(loadSession);

  const login = useCallback(async (id: string, password: string): Promise<string | null> => {
    try {
      const res = await authApi.login(id, password);
      const data = res.data;
      if (!data.result) {
        return data.message || '로그인 실패';
      }
      const baseUser: UserInfo = {
        idUser: data.idUser,
        noEmp: data.noEmp,
        name: data.name,
        authority: data.authority,
        admin: data.admin,
        position: data.position ?? '-',
      };
      const user = applyDisplayName(baseUser);
      localStorage.setItem('token', data.token);
      localStorage.setItem('user', JSON.stringify(user));
      setSession({ token: data.token, user });
      return null; // no error
    } catch (err: any) {
      const msg = err.response?.data?.message || '서버 연결에 실패했습니다.';
      return msg;
    }
  }, []);

  const logout = useCallback(() => {
    localStorage.removeItem('token');
    localStorage.removeItem('user');
    localStorage.removeItem('loggedIn');
    localStorage.removeItem('selectedRole');
    setSession(null);
  }, []);

  return (
    <AuthContext.Provider value={{
      isLoggedIn: session !== null,
      user: session?.user ?? null,
      token: session?.token ?? null,
      login,
      logout,
    }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
