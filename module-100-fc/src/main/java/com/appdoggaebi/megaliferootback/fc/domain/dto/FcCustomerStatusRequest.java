package com.appdoggaebi.megaliferootback.fc.domain.dto;

/**
 * 진행상태 변경 요청 DTO.
 *
 * progressStatus: '대기' / '진행' / '계약' / '취소'
 */
public record FcCustomerStatusRequest(String progressStatus) {}
