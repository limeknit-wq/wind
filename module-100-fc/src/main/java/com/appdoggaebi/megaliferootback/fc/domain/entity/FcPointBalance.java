package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.springframework.web.server.ResponseStatusException;

import org.springframework.http.HttpStatus;
import java.time.LocalDateTime;

/**
 * FC 포인트 잔액 (테이블: FC_포인트_잔액). 사원당 1행.
 */
@Entity
@Table(name = "FC_포인트_잔액")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcPointBalance {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "잔액", nullable = false)
    private Long balance;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcPointBalance zeroFor(String employeeCode) {
        FcPointBalance b = new FcPointBalance();
        b.employeeCode = employeeCode;
        b.balance = 0L;
        b.modifiedAt = LocalDateTime.now();
        return b;
    }

    /** 잔액 증가 (충전/환불). 반환: 증가 후 잔액. */
    public long increase(long amount) {
        if (amount <= 0) throw new IllegalArgumentException("amount must be positive: " + amount);
        this.balance = (this.balance == null ? 0 : this.balance) + amount;
        this.modifiedAt = LocalDateTime.now();
        return this.balance;
    }

    /** 잔액 차감 (사용). 잔액 부족 시 400. 반환: 차감 후 잔액. */
    public long decrease(long amount) {
        if (amount <= 0) throw new IllegalArgumentException("amount must be positive: " + amount);
        long current = this.balance == null ? 0 : this.balance;
        if (current < amount) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST,
                    "포인트 잔액 부족 (현재: " + current + ", 차감 요청: " + amount + ")");
        }
        this.balance = current - amount;
        this.modifiedAt = LocalDateTime.now();
        return this.balance;
    }
}
