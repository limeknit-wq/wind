package com.appdoggaebi.megaliferootback.fc.codef.contract.service;

import com.appdoggaebi.megaliferootback.fc.codef.client.CodefClient;
import com.appdoggaebi.megaliferootback.fc.codef.client.CodefRsaEncoder;
import com.appdoggaebi.megaliferootback.fc.codef.contract.dto.ContractInfoAuthInput;
import com.appdoggaebi.megaliferootback.fc.codef.contract.dto.ContractVerifyValue;
import com.appdoggaebi.megaliferootback.fc.codef.dto.TwoWayContext;
import org.springframework.stereotype.Service;

import java.util.LinkedHashMap;
import java.util.Map;

@Service
public class CodefContractService {

    private static final String CONTRACT_PATH = "/v1/kr/insurance/0001/credit4u/contract-info";

    private final CodefClient codefClient;
    private final CodefRsaEncoder rsaEncoder;

    public CodefContractService(CodefClient codefClient, CodefRsaEncoder rsaEncoder) {
        this.codefClient = codefClient;
        this.rsaEncoder = rsaEncoder;
    }

    public Map<String, Object> start(ContractInfoAuthInput input) {
        return codefClient.post(CONTRACT_PATH, basePayload(input));
    }

    public Map<String, Object> resume(ContractInfoAuthInput input,
                                      TwoWayContext twoWay,
                                      ContractVerifyValue verify) {
        if (twoWay == null || twoWay.getJobIndex() == null || twoWay.getThreadIndex() == null
                || twoWay.getJti() == null || twoWay.getTwoWayTimestamp() == null) {
            throw new IllegalArgumentException("twoWay 컨텍스트 누락");
        }
        if (verify == null || verify.getKind() == null) {
            throw new IllegalArgumentException("verify 누락");
        }

        Map<String, Object> payload = basePayload(input);
        if ("sms".equals(verify.getKind())) {
            if (verify.getSmsAuthNo() == null || verify.getSmsAuthNo().isBlank()) {
                throw new IllegalArgumentException("smsAuthNo 누락");
            }
            payload.put("smsAuthNo", verify.getSmsAuthNo());
            payload.put("simpleAuth", "");
        } else if ("simple".equals(verify.getKind())) {
            payload.put("smsAuthNo", "");
            payload.put("simpleAuth", Boolean.TRUE.equals(verify.getOk()) ? "1" : "0");
        } else {
            throw new IllegalArgumentException("알 수 없는 verify.kind: " + verify.getKind());
        }
        payload.put("is2Way", true);
        Map<String, Object> twoWayInfo = new LinkedHashMap<>();
        twoWayInfo.put("jobIndex", twoWay.getJobIndex());
        twoWayInfo.put("threadIndex", twoWay.getThreadIndex());
        twoWayInfo.put("jti", twoWay.getJti());
        twoWayInfo.put("twoWayTimestamp", twoWay.getTwoWayTimestamp());
        payload.put("twoWayInfo", twoWayInfo);
        return codefClient.post(CONTRACT_PATH, payload);
    }

    private Map<String, Object> basePayload(ContractInfoAuthInput input) {
        if (input == null || input.getId() == null || input.getPassword() == null
                || input.getUserName() == null || input.getBirthDate() == null
                || input.getPhoneNo() == null || input.getTelecom() == null) {
            throw new IllegalArgumentException("필수 입력 누락 (id/password/userName/birthDate/phoneNo/telecom)");
        }
        Map<String, Object> p = new LinkedHashMap<>();
        p.put("organization", "0001");
        p.put("id", input.getId());
        p.put("password", rsaEncoder.encrypt(input.getPassword()));
        p.put("type", "0");
        p.put("userName", input.getUserName());
        p.put("birthDate", input.getBirthDate());
        p.put("identityEncYn", "N");
        p.put("phoneNo", input.getPhoneNo());
        p.put("telecom", input.getTelecom());
        p.put("timeOut", "170");
        p.put("authMethod", orDefault(input.getAuthMethod(), "0"));
        p.put("applicationType", "0");
        return p;
    }

    private static String orDefault(String v, String def) {
        return v == null || v.isBlank() ? def : v;
    }
}
