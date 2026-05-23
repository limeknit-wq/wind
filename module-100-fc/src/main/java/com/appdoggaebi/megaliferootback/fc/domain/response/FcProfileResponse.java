package com.appdoggaebi.megaliferootback.fc.domain.response;

/**
 * 본인 프로필 조회 응답.
 *
 * 1차 범위: 사원마스터$$ 의 본인 row + 직책명(SY_HRCODE CL_CODE='IS10').
 * 부서/직책은 readonly 표시용. 사진/bio/태어난 시간 등은 2차에서 추가.
 */
public record FcProfileResponse(
        String employeeCode,    // 사원코드 (readonly)
        String name,            // 사원명 (수정 가능)
        String email,           // 이메일 (수정 가능)
        String phone,           // 휴대폰 (수정 가능)
        String birthDate,       // 실제생일 YYYYMMDD (수정 가능, 비어있을 수 있음)
        String position,        // 직책명 (readonly, 없으면 "-")
        String joinDate,        // 입사일자 YYYYMMDD (readonly)
        String employeeType,    // 사원구분 한글명 (영업사원/내근, readonly)
        String employmentType,  // 재직구분 한글명 (위촉/재직 등, readonly)
        String zipcode,         // 현주소우편번호 (readonly, 1차)
        String address          // 현주소1 (readonly, 1차)
) {}
