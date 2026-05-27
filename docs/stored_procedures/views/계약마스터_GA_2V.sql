




/*left outer join 계약마스터_자동차상세_GA e(nolock) on a.제휴사 = e.제휴사 and a.증권번호 = e.증권번호
 LEFT OUTER JOIN SY_HRCODE AS F(NOLOCK) ON A.제휴사 = F.CD_CODE
 where 
 2019-04-16, 백지수과장, 제이케이멤버스퇴사사원은 업적에서 조회안되도록요청
 미래라이프(0000008)->수원본부(0002994)->인스파트너스수원(0002995)->A팀(0002996)
   isnull(c.팀,'') <> '0002996'*/
CREATE VIEW [dbo].[계약마스터_GA_2V]
AS
SELECT  a.계약코드, a.모집사원코드, d.사원명 AS 모집사원명, d.점포코드 AS 모집_점포코드, d.직상점포코드 AS 모집_직상점포, a.수금사원코드, c.사원명 AS 수금사원명, 
               c.점포코드 AS 수금_점포코드, c.직상점포코드 AS 수금_직상점포, ISNULL(a.계약구분, '') AS 계약구분, a.증권번호, a.제휴사,
			   ISNULL(hr.STR_RELATION3, N'') AS 중분류, ISNULL(hr.STR_RELATION4, N'') AS 소분류,
			   a.상품종류, a.상품코드, a.상품명, '' AS 대표상품명, a.구분, a.계약일자, a.개시일자, a.만기일자, a.보험만기,
			   CASE WHEN a.보험만기 = '' THEN '' ELSE a.보험만기구분 END AS 보험만기구분,
			   a.납입기간, CASE WHEN a.납입기간 = '' THEN '' ELSE a.납입구분 END AS 납입구분,

               /*
			   CASE WHEN a.계약상태 IN ('C01') AND isnull(계약구분, '') NOT IN ('자동차', '일반') AND 
               a.납입방법 NOT IN ('일시납', '년납', '연납') AND (계약일자 IS NULL OR
               계약일자 <> '') AND isnull(계약상세상태, '') NOT IN ('계약계류', '기타만기', '납입면제', '납입완료', '만기', '만기경과', '만기미환급', '만기소멸', '사고', '사고소멸', '사망감소', 
               '사망종료', '이재소멸', '전손', '선납') THEN CASE WHEN (a.최종납입월도 IS NULL OR
               a.최종납입월도 = '000000' OR
               a.최종납입월도 = '') THEN CASE WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 = 2 THEN '연체' WHEN datediff(month, 
               LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 > 2 THEN '실효' ELSE b2.NM_CODE END ELSE CASE WHEN datediff(month, LEFT(isnull(a.최종납입월도, 
               a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 = 2 THEN '연체' WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), 
               getdate(), 112)) - a.보류회차 > 2 THEN '실효' ELSE b2.NM_CODE END END ELSE CASE WHEN a.계약상태 = '' THEN '정상' ELSE b2.NM_CODE END END AS 수납상태,
               */
               -- 2025-03-25, 수납상태 가독성변경
               (CASE
                    WHEN a.계약상태 IN ('C01') AND isnull(계약구분, '') NOT IN ('자동차', '일반') AND  a.납입방법 NOT IN ('일시납', '년납', '연납') AND (계약일자 IS NULL OR 계약일자 <> '')
                                AND isnull(계약상세상태, '') NOT IN ('계약계류', '기타만기', '납입면제', '납입완료', '만기', '만기경과', '만기미환급', '만기소멸', '사고', '사고소멸', '사망감소', '사망종료', '이재소멸', '전손', '선납') THEN
                        (CASE
                            WHEN (a.최종납입월도 IS NULL OR a.최종납입월도 = '000000' OR a.최종납입월도 = '') THEN
                                (CASE
                                    WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 = 2 THEN '연체'
                                    WHEN datediff(month, LEFT(a.계약일자, 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 > 2 THEN '실효'
                                    ELSE b2.NM_CODE
                                END)
                            WHEN a.계약상세상태 IN('24','감액완납') then '정상' -- 2025-03-22 추가, 강현미팀장
                            ELSE
                                (CASE
                                    WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 = 2 THEN '연체'
                                    WHEN datediff(month, LEFT(isnull(a.최종납입월도, a.계약일자), 6) + '01', CONVERT(varchar(10), getdate(), 112)) - a.보류회차 > 2 THEN '실효'
                                    ELSE b2.NM_CODE
                                END)
                        END)
                    ELSE
                        (CASE
                            WHEN a.계약상태 = '' THEN '정상'
                            ELSE b2.NM_CODE
                        END)
               END) AS 수납상태,
               
               a.계약상태, 
               b2.NM_CODE AS 계약상태명, a.계약자, a.피보험자, a.계약자주민번호, a.피보험자주민번호, a.사업자등록번호, a.납입보험료, a.환산보험료, a.환산보험료2차, a.환산보험료3차, 
               0 AS 환산P, a.효율성적, (CASE WHEN c.사업단 = '0000000008' THEN dbo.f_조정환산액_E(a.계약일자, a.제휴사, B.STR_RELATION2, a.상품종류, a.상품명, a.환산보험료, 
               a.납입보험료, replace(replace(a.납입기간, '.', ''), '년간', ''), a.납입방법, c.사업단, c.본부) ELSE 0 END) AS 조정환산액, a.차량번호,
               convert(numeric(18,0),(case
                    when isnull(a.납입방법,'') = '월납'            then a.납입보험료
                    when isnull(a.납입방법,'') = '2월납'           then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/2 end)
                    when isnull(a.납입방법,'') = '6월납'           then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/6 end)
                    when isnull(a.납입방법,'') IN ('년납', '연납') then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/12 end)
                    when isnull(a.납입방법,'') = '일시납 '         then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/120 end)
                    else 0
               end)) as 월납화보험료,  -- 2025-03-17 추가
               c.사업단 AS 사업단코드, c.사업단명, 
               c.본부 AS 본부코드, c.본부명, c.지점 AS 지점코드, c.지점명, c.센터 AS 센터코드, c.센터명, c.팀 AS 팀코드, c.팀명, a.비고 + ' ' + ISNULL(a.구증권번호, '') AS 비고, a.초회납일, 
               a.이체일자, a.수금방법, ISNULL(a.납입방법, '') AS 납입방법, a.계약자구분, a.피보험자구분, ISNULL(b.NM_CODE, '') AS 보험사명, ISNULL(b.CD_CODE, '') AS 보험사코드, 
               ISNULL(c.사업단명, '') + ' > ' + ISNULL(c.본부명, '') + ' > ' + ISNULL(c.지점명, '') + ' > ' + ISNULL(c.센터명, '') + ' > ' + ISNULL(c.팀명, '') AS 조직명, ISNULL(d.사업단명, '') 
               + ' > ' + ISNULL(d.본부명, '') + ' > ' + ISNULL(d.지점명, '') + ' > ' + ISNULL(d.센터명, '') + ' > ' + ISNULL(d.팀명, '') AS GA_조직명, (CASE WHEN LEFT(a.제휴사, 4) 
               = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분, a.납입회차 AS 경과회차, a.납입회차, a.최종납입월도, a.최종납입일자, a.보류회차, 0 AS 연체회차, a.상태변경일자, 
               a.본인가족여부, a.부활일자, a.지역, (CASE WHEN a.계약등록구분 = '수납등록' THEN '수납등록' ELSE '' END) AS 계약등록구분, a.수납적용일자, a.등록자, a.수정자, a.시스템일자, 
               '' AS 자동차번호, a.이관계약, a.세제적격, a.계약상세상태, 'IS139_' + a.계약상태 AS 상세상태분류, c.재직구분, a.구증권번호, a.DB계약적용여부, a.보종코드, a.보종상세, 
               ISNULL(a.간편등록일자, '') AS 간편등록일자, a.보험사상품코드
FROM     dbo.계약마스터_GA AS a WITH (nolock) LEFT OUTER JOIN
               dbo.SY_HRCODE AS b WITH (nolock) ON a.제휴사 = b.CD_CODE AND b.CL_CODE = 'IS01' AND b.YN_USE = 'T' LEFT OUTER JOIN
               dbo.SY_HRCODE AS b2 WITH (nolock) ON a.계약상태 = b2.CD_CODE AND b2.CL_CODE = 'IS139' LEFT OUTER JOIN
               dbo.사원마스터V AS c WITH (nolock) ON a.수금사원코드 = c.사원코드 LEFT OUTER JOIN
               dbo.사원마스터V AS d WITH (nolock) ON a.모집사원코드 = d.사원코드 LEFT OUTER JOIN
               dbo.SY_HRCODE AS hr WITH (nolock) ON A.보종코드 = hr.CD_CODE AND hr.CL_CODE = 'IS22'	-- 2023-03-07 이상협 : 중분류 필요로 계약마스터2V 소스 붙여넣음
