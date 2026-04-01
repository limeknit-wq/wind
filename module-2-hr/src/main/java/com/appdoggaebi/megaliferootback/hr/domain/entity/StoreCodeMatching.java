package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "점포코드매칭")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreCodeMatching {

    @Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "과거조직코드", length = 10)
    private String previousOrganizationCode;

    @Column(name = "과거점포코드", length = 10)
    private String previousStoreCode;

}