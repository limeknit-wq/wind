package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.response.KniaCleanAgentInfo;
import com.appdoggaebi.megaliferootback.fc.external.KniaCleanClient;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

/**
 * 실험실 — e-클린 보험설계사 정보 조회.
 *
 * <p>본 모듈은 단순 패스스루. 캐시/저장 안 함(데이터 보관 X 정책). 인증/격리는 컨트롤러 레벨에서 처리.
 */
@Service
@RequiredArgsConstructor
public class FcLabEcleanService {

    private final KniaCleanClient client;

    public KniaCleanAgentInfo lookup(String name, String uno) {
        return client.lookup(name, uno);
    }
}
