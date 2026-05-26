package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * 토스 웹훅 수신 이력 (테이블: FC_웹훅_수신이력).
 *
 * 멱등 처리: tosspayments-webhook-transmission-id 헤더를 PK 역할로 사용.
 * 동일 transmission-id 재수신 시 즉시 200 OK 반환 (처리 안 함).
 */
@Entity
@Table(name = "FC_웹훅_수신이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcWebhookHistory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "전송ID", nullable = false, length = 100, unique = true)
    private String transmissionId;

    @Column(name = "이벤트타입", length = 50)
    private String eventType;

    @Column(name = "주문번호", length = 64)
    private String orderId;

    @Nationalized
    @Column(name = "바디", columnDefinition = "NVARCHAR(MAX)")
    private String body;

    /** OK / DUPLICATE / INVALID_SECRET / ERROR */
    @Column(name = "처리결과", nullable = false, length = 20)
    private String result;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    public static FcWebhookHistory of(String transmissionId, String eventType, String orderId,
                                      String body, String result) {
        FcWebhookHistory w = new FcWebhookHistory();
        w.transmissionId = transmissionId;
        w.eventType = eventType;
        w.orderId = orderId;
        w.body = body;
        w.result = result;
        w.registeredAt = LocalDateTime.now();
        return w;
    }
}
