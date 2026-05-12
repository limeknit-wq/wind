package com.appdoggaebi.megaliferootback.fc.security;

import lombok.Getter;
import lombok.RequiredArgsConstructor;

/**
 * 현재 요청을 보낸 FC 사용자 컨텍스트. JWT 클레임에서 추출됨.
 *
 * - noEmp: 사원코드 (모든 데이터 스코핑의 기준)
 * - authority: 권한 코드 ("FC_ADMIN" / "FC_USER")
 */
@Getter
@RequiredArgsConstructor
public class FcUserContext {

    private final String noEmp;
    private final String authority;

    /** FC 관리자 여부 (CD_AUTHORITY = FC_ADMIN). 전체 데이터 조회/관리 권한 분기에 사용. */
    public boolean isAdmin() {
        return "FC_ADMIN".equals(authority);
    }
}
