import { createContext, useContext, useState, useCallback } from 'react';

interface AuthContextValue {
  isLoggedIn: boolean;
  login: (id: string, password: string) => boolean;
  logout: () => void;
}

const AuthContext = createContext<AuthContextValue>({
  isLoggedIn: false,
  login: () => false,
  logout: () => {},
});

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [isLoggedIn, setIsLoggedIn] = useState(() => sessionStorage.getItem('loggedIn') === 'true');

  const login = useCallback((_id: string, _password: string) => {
    sessionStorage.setItem('loggedIn', 'true');
    setIsLoggedIn(true);
    return true;
  }, []);

  const logout = useCallback(() => {
    sessionStorage.removeItem('loggedIn');
    setIsLoggedIn(false);
  }, []);

  return (
    <AuthContext.Provider value={{ isLoggedIn, login, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

export function useAuth() {
  return useContext(AuthContext);
}
