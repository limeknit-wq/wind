




/* 보종코드 
 LEFT OUTER JOIN	계약_계약상태값관리 AS S3 (NOLOCK) ON A.계약상태_원수사 = S3.원수사계약상태	AND		A.보험사코드 = S3.보험사코드 AND		S3.구분 = '계약'*/
CREATE VIEW [dbo].[계약마스터2V]
AS
SELECT A.보험사코드, F.NM_CODE AS 보험사명, F.STR_RELATION2 AS 보험사구분, A.증권번호, A.단체증권번호, A.차량번호, A.계약일자, A.보험개시일자, A.보험종기일자, A.보종코드, 
               A.보종상세, A.상품코드, A.상품군, A.상품명, ISNULL(hr.STR_RELATION1, N'') AS 계약구분, ISNULL(hr.STR_RELATION3, N'') AS 중분류, ISNULL(hr.STR_RELATION4, N'') AS 소분류, ISNULL(hr.STR_RELATION5, N'') AS 상품종류, 
               A.납입주기, A.수금방법, A.납기코드, A.납기명, A.납입기간종류, A.보험기간, A.보험기간종류, A.만기일자, A.만기일자2, A.소멸일자, A.도래회차, A.최종납입회차, A.최종납입일, 
               A.최종납입월도, A.보험가입금액, A.초회보험료, A.원보험료, A.실보험료, A.월납P, A.월납환산P, A.보험사환산P_1차년도, A.보험사환산P_2차년도, A.보험사환산P_3차년도, 
               A.환산P_1차년도, A.환산P_2차년도, A.환산P_3차년도, A.계약자구분, A.계약자명, A.계약자주민번호, A.계약자외국인구분, A.주피보험자구분, A.주피보험자명, 
               A.주피보험자주민번호, A.주피보험자외국인구분, A.이체일자, A.계약이관구분, A.배서구분, A.접수상태, A.수금상태, A.조정율, A.상품별환산율, A.계약상태, 
               st.NM_CODE AS 계약상태명, A.계약상태_원수사, A.계약상태_지사, A.계약상세상태, A.반송사유, '' AS 반송사유명,
               /*
               CASE WHEN a.계약상태 IN ('C01') AND isnull(hr.STR_RELATION1, '') 
               NOT IN ('자동차', '일반') AND isnull(납입주기, '') = '월납' AND ISDATE(A.최종납입월도 + '01') = 1 AND (계약일자 IS NULL OR
               계약일자 <> '') AND isnull(계약상세상태, '') NOT IN ('05', '07', '08', '09', '10', '11', '14', '16', '17', '18', '19', '20', '21', '22') THEN CASE WHEN (a.최종납입월도 IS NULL OR
               a.최종납입월도 = '000000' OR
               a.최종납입월도 = '') THEN CASE WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 2 THEN '연체' WHEN datediff(month, LEFT(a.계약일자, 6) + '01', 
               CONVERT(varchar(10), getdate(), 112)) = 3 THEN '실효예정' WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) 
               > 3 THEN '실효' ELSE '정상' END ELSE CASE WHEN a.보험사코드 IN ('ISR116', 'ISR212') THEN CASE WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', 
               CONVERT(varchar(10), getdate(), 112)) = 3 THEN '연체' WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) 
               = 4 THEN '실효예정' WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) 
               > 4 THEN '실효' ELSE '정상' END ELSE CASE WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) 
               = 2 THEN '연체' WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 3 THEN '실효예정' WHEN datediff(month, 
               LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) 
               > 3 THEN '실효' ELSE '정상' END END END ELSE CASE WHEN a.계약상태 = '' THEN '정상' ELSE st.NM_CODE END END AS 수납상태,
               */
               CASE
                   WHEN a.계약상태 IN ('C01') AND isnull(hr.STR_RELATION1, '')  NOT IN ('자동차', '일반') AND isnull(납입주기, '') = '월납' AND ISDATE(A.최종납입월도 + '01') = 1 AND (계약일자 IS NULL OR 계약일자 <> '') AND isnull(계약상세상태, '') NOT IN ('05', '07', '08', '09', '10', '11', '14', '16', '17', '18', '19', '20', '21', '22') THEN
                       CASE
                           WHEN (a.최종납입월도 IS NULL OR a.최종납입월도 = '000000' OR a.최종납입월도 = '') THEN
                               CASE
                                   WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 2 THEN '연체'
                                   WHEN datediff(month, LEFT(a.계약일자, 6) + '01',  CONVERT(varchar(10), getdate(), 112)) = 3 THEN '실효예정'
                                   WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112))  > 3 THEN '실효'
                                   ELSE '정상'
                               END
                           WHEN a.계약상세상태 = '24' then '정상' -- 2025-03-22 추가, 강현미팀장
                           ELSE
                               CASE
                                   WHEN a.보험사코드 IN ('ISR116', 'ISR212') THEN
                                       CASE
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 3 THEN '연체'
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 4 THEN '실효예정'
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) > 4 THEN '실효'
                                           ELSE '정상'
                                       END
                                   ELSE
                                       CASE
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 2 THEN '연체'
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) = 3 THEN '실효예정'
                                           WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) > 3 THEN '실효'
                                           ELSE '정상'
                                       END
                               END
                       END 
                   ELSE
                       CASE
                           WHEN a.계약상태 = '' THEN '정상'
                           ELSE st.NM_CODE
                       END
               END AS 수납상태,
               
               (CASE WHEN D .사업단 IN ('0000000008') 
               THEN dbo.f_조정환산액_E(a.계약일자, a.보험사코드, F.STR_RELATION2, hr.STR_RELATION5, a.상품명, a.환산P_1차년도, a.원보험료, a.납기코드, a.납입주기, D .사업단, D .본부) 
               ELSE 0 END) AS 조정환산액,
               CONVERT(NUMERIC(18,0),(CASE
                    WHEN ISNULL(A.납입주기,'') = '월납'            THEN A.원보험료
                    WHEN ISNULL(A.납입주기,'') = '2월납'           THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/2 END)
                    WHEN ISNULL(A.납입주기,'') = '6월납'           THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/6 END)
                    WHEN ISNULL(A.납입주기,'') IN ('년납', '연납') THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/12 END)
                    WHEN ISNULL(A.납입주기,'') = '일시납 '         THEN (CASE WHEN ISNULL(원보험료,0) = 0 THEN 0 ELSE A.원보험료/120 END)
                    ELSE 0
               END)) AS 월납화보험료, -- 2025-03-17 추가
               A.모집사용인코드, A.모집사원코드, B.사원명 AS 모집_사원명, B.휴대폰 AS 모집_휴대폰, B.점포코드 AS 모집_점포코드, B.점포명 AS 모집_점포명, 
               B.사업단 AS 모집_사업단, B.본부 AS 모집_본부, B.지점 AS 모집_지점, B.센터 AS 모집_센터, B.팀 AS 모집_팀, B.회사명 AS 모집_회사명, B.사업단명 AS 모집_사업단명, 
               B.본부명 AS 모집_본부명, B.지점명 AS 모집_지점명, B.센터명 AS 모집_센터명, B.팀명 AS 모집_팀명, B.직상점포코드 AS 모집_직상점포, A.수금사용인코드, A.수금사원코드, 
               D.사원명 AS 수금_사원명, D.휴대폰 AS 수금_휴대폰, D.점포코드 AS 수금_점포코드, D.점포명 AS 수금_점포명, D.사업단 AS 수금_사업단, D.본부 AS 수금_본부, 
               D.지점 AS 수금_지점, D.센터 AS 수금_센터, D.팀 AS 수금_팀, D.회사명 AS 수금_회사명, D.사업단명 AS 수금_사업단명, D.본부명 AS 수금_본부명, D.지점명 AS 수금_지점명, 
               D.센터명 AS 수금_센터명, D.팀명 AS 수금_팀명, D.직상점포코드 AS 수금_직상점포, A.원수사수금사용인코드, A.원수사수금사원코드, A.비고, A.수정일자, 
               E.사원명 AS 최종수정사원명, A.상태변경일자, A.전입일, A.전출일, A.보험사상품코드
FROM     dbo.계약마스터 AS A WITH (NOLOCK) INNER JOIN
               dbo.SY_HRCODE AS F WITH (NOLOCK) ON A.보험사코드 = F.CD_CODE AND F.CL_CODE = 'IS01' AND F.YN_USE = 'T' LEFT OUTER JOIN
               dbo.사원마스터V AS B WITH (NOLOCK) ON A.모집사원코드 = B.사원코드 LEFT OUTER JOIN
               dbo.사원마스터V AS D WITH (NOLOCK) ON A.수금사원코드 = D.사원코드 LEFT OUTER JOIN
               dbo.사원마스터 AS E WITH (NOLOCK) ON A.수정사원코드 = E.사원코드 LEFT OUTER JOIN
               dbo.SY_HRCODE AS st WITH (nolock) ON A.계약상태 = st.CD_CODE AND st.CL_CODE = 'IS139' LEFT OUTER JOIN
               dbo.SY_HRCODE AS hr WITH (nolock) ON A.보종코드 = hr.CD_CODE AND hr.CL_CODE = 'IS22'
