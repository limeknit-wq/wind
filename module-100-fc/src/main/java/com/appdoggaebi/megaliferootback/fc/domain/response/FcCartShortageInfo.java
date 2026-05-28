package com.appdoggaebi.megaliferootback.fc.domain.response;

/** 카트 결제 prepare 시 풀 부족 라인 정보. 409 body 에 배열로 담김 → 프론트가 자동 수량 조정. */
public record FcCartShortageInfo(
        Long cartLineId,
        String productKey,
        String regionGroup,
        Integer requested,
        Long available
) {}
