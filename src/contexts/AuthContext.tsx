import { createContext, useContext, useState, useCallback } from 'react';
import { authApi } from '../api/auth';

export interface UserInfo {
  idUser: string;
  noEmp: string;
  name: string;
  authority: string;
  admin: boolean;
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
  const token = sessionStorage.getItem('token');
  const userJson = sessionStorage.getItem('user');
  if (token && userJson) {
    try {
      return { token, user: JSON.parse(userJson) };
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
      const user: UserInfo = {
        idUser: data.idUser,
        noEmp: data.noEmp,
        name: data.name,
        authority: data.authority,
        admin: data.admin,
      };
      sessionStorage.setItem('token', data.token);
      sessionStorage.setItem('user', JSON.stringify(user));
      setSession({ token: data.token, user });
      return null; // no error
    } catch (err: any) {
      const msg = err.response?.data?.message || '서버 연결에 실패했습니다.';
      return msg;
    }
  }, []);

  const logout = useCallback(() => {
    sessionStorage.removeItem('token');
    sessionStorage.removeItem('user');
    sessionStorage.removeItem('loggedIn');
    sessionStorage.removeItem('selectedRole');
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
