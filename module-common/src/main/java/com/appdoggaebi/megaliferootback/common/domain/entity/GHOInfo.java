package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "공휴일_정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class GHOInfo {

    @Id
    @Column(name = "일자", columnDefinition = "char(8)")
    private String dateValue;

    @Column(name = "명칭", length = 50)
    private String name;

}