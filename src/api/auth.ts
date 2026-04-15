import axios from 'axios';

const baseURL = import.meta.env.VITE_API_BASE_URL || '/api';

/** auth API는 인터셉터 없이 raw axios 사용 (토큰 없이 호출) */
const authClient = axios.create({
  baseURL,
  timeout: 10000,
  headers: { 'Content-Type': 'application/json' },
});

export interface LoginResponse {
  result: boolean;
  message: string;
  token: string;
  idUser: string;
  noEmp: string;
  name: string;
  authority: string;
  admin: boolean;
}

export const authApi = {
  login: (idUser: string, password: string) =>
    authClient.post<LoginResponse>('/v1/auth/login', { idUser, password }),
};
