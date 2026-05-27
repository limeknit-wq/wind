package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointBalance;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedger;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedgerType;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPointBalanceResponse;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcPointLedgerItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcPaymentQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcPointBalanceQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcPointLedgerQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.format.DateTimeFormatter;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * 포인트 잔액·원장 서비스.
 *
 * 모든 잔액 변경은 (잔액 UPDATE + 원장 INSERT) 한 트랜잭션 안에서 수행.
 * 비관적 락(findWithLock)으로 동시 충전·사용 경합 방지.
 */
@Service
@RequiredArgsConstructor
public class FcPointService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final FcPointBalanceQdslRepository balanceRepository;
    private final FcPointLedgerQdslRepository ledgerRepository;
    private final FcPaymentQdslRepository paymentRepository;

    /** 충전 (결제 승인 성공 시). */
    @Transactional
    public long charge(String employeeCode, long amount, Long paymentId, String memo) {
        FcPointBalance b = balanceRepository.findWithLockByEmployeeCode(employeeCode)
                .orElseGet(() -> balanceRepository.save(FcPointBalance.zeroFor(employeeCode)));
        long after = b.increase(amount);
        ledgerRepository.save(FcPointLedger.of(employeeCode, FcPointLedgerType.CHARGE, amount, after, paymentId, memo));
        return after;
    }

    /** 사용 (Cart 결제 등 — 잔액 부족 시 400). */
    @Transactional
    public long use(String employeeCode, long amount, Long paymentId, String memo) {
        FcPointBalance b = balanceRepository.findWithLockByEmployeeCode(employeeCode)
                .orElseGet(() -> balanceRepository.save(FcPointBalance.zeroFor(employeeCode)));
        long after = b.decrease(amount);
        ledgerRepository.save(FcPointLedger.of(employeeCode, FcPointLedgerType.USE, -amount, after, paymentId, memo));
        return after;
    }

    /** 충전 결제 취소에 따른 환불 — 이전에 충전된 포인트 회수 (잔액 차감). */
    @Transactional
    public long refund(String employeeCode, long amount, Long paymentId, String memo) {
        FcPointBalance b = balanceRepository.findWithLockByEmployeeCode(employeeCode)
                .orElseGet(() -> balanceRepository.save(FcPointBalance.zeroFor(employeeCode)));
        // 환불은 차감 (이전에 충전된 포인트 회수). 잔액 부족 시에도 음수 허용 안 함 → decrease 에러
        long after = b.decrease(amount);
        ledgerRepository.save(FcPointLedger.of(employeeCode, FcPointLedgerType.REFUND, -amount, after, paymentId, memo));
        return after;
    }

    /** 상품 결제 취소에 따른 포인트 복원 — 사용됐던 포인트를 잔액으로 되돌림 (잔액 증가). */
    @Transactional
    public long restore(String employeeCode, long amount, Long paymentId, String memo) {
        FcPointBalance b = balanceRepository.findWithLockByEmployeeCode(employeeCode)
                .orElseGet(() -> balanceRepository.save(FcPointBalance.zeroFor(employeeCode)));
        long after = b.increase(amount);
        // ledger type=REFUND, amount=+amount → 부호로 "사용 환불(+)" vs "충전 환불(-)" 구분
        ledgerRepository.save(FcPointLedger.of(employeeCode, FcPointLedgerType.REFUND, amount, after, paymentId, memo));
        return after;
    }

    @Transactional(readOnly = true)
    public FcPointBalanceResponse getBalance(String employeeCode) {
        long balance = balanceRepository.findById(employeeCode).map(FcPointBalance::getBalance).orElse(0L);
        return new FcPointBalanceResponse(employeeCode, balance);
    }

    @Transactional(readOnly = true)
    public Page<FcPointLedgerItem> getLedger(String employeeCode, FcPointLedgerType type, Pageable pageable) {
        Page<com.appdoggaebi.megaliferootback.fc.domain.entity.FcPointLedger> page =
                ledgerRepository.search(employeeCode, type, pageable);
        // 결제일련번호 → 주문번호 매핑 (현재 페이지 한정, in 절 일괄 조회)
        Map<Long, String> orderIdByPaymentId = paymentRepository.findOrderIdsByIds(
                page.getContent().stream().map(l -> l.getPaymentId()).filter(Objects::nonNull)
                        .collect(Collectors.toSet()));
        return page.map(l -> new FcPointLedgerItem(
                l.getId(), l.getType().name(), l.getAmount(), l.getBalanceAfter(),
                l.getPaymentId(),
                l.getPaymentId() == null ? null : orderIdByPaymentId.get(l.getPaymentId()),
                l.getMemo(), DATETIME_FMT.format(l.getRegisteredAt())));
    }
}
