









 
 -- select top 100 * from 계약마스터_통계V_GA (nolock)
CREATE VIEW [dbo].[계약마스터_통계V_GA]
AS

SELECT  a.계약코드
		, a.모집사원코드, d.사원명 AS 모집사원명, d.점포코드 as 모집_점포코드, d.직상점포코드 as 모집_직상점포
		, a.수금사원코드, c.사원명 AS 수금사원명, c.점포코드 as 수금_점포코드, c.직상점포코드 as 수금_직상점포
		, isnull(a.계약구분,'') 계약구분, a.증권번호, a.제휴사, a.상품종류, a.상품코드, 
        a.상품명, '' as 대표상품명,
		a.구분, a.계약일자, a.개시일자,a.만기일자, a.보험만기, case when a.보험만기 = '' then '' else a.보험만기구분 end 보험만기구분, 
		a.납입기간, case when a.납입기간='' then '' else a.납입구분 end 납입구분 
		 
		, case when  a.계약상태 in ('C01') 
					and isnull(계약구분,'') not in ('자동차','일반') 
					and isnull(납입방법,'') = '월납'  -- not in ('일시납','년납','12개월납','12회분납','2개월납','3개월납','6개월납') 
					AND ISDATE(A.최종납입월도 + '01') = 1 
				    and (계약일자 is null or 계약일자 <> '') 
		            and isnull(계약상세상태,'') not in ('05','07','08','09','10','11','14','16','17','18','19','20','21','22')
					-- 05: 납입면제, 07: 납입완료, 08: 선납, 09: 만기, 10: 사고소멸, 11: 사망종료, 14: 전손, 16: 기타만기, 17: 만기경과, 18: 만기미환급, 19: 만기소멸, 20: 사고,  21: 사망감소, 22: 이재소멸
					then      
							case when (a.최종납입월도 is null or  a.최종납입월도='000000' or  a.최종납입월도='') then  
									case when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  = 2 then '연체' 
									     when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  = 3 then '실효예정'
									     when datediff(month, left(a.계약일자,6)+'01', convert(varchar(10),getdate(),112))  > 3 then '실효'
									     else '정상' end
								 else
									case when a.제휴사 in ('ISR116','ISR212') then  -- NH생명, 농협손보   select * from 보험사코드 
											  case when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  = 3 then '연체'  
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  = 4 then '실효예정'
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))  > 4 then '실효'
												   else '정상' end
									   
										 else 
											  case when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   = 2 then '연체' 
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   = 3 then '실효예정'
												   when datediff(month, left(isnull(a.최종납입월도,a.계약일자),6)+'01', convert(varchar(10),getdate(),112))   > 3 then '실효'
												   else '정상' end
									end    
						    end		 
					else case when a.계약상태 = '' then '정상' else b2.NM_CODE end 
			   end as 수납상태 ,
			   
			    
		  isnull(a.계약상태,'') as 계약상태,
		  b2.NM_CODE as 계약상태명,
		 
		a.계약자, a.피보험자, a.계약자주민번호 , 
       a.피보험자주민번호, a.사업자등록번호, a.납입보험료, a.환산보험료, a.환산보험료2차,a.환산보험료3차,
	   /*
	   convert(numeric(18,0), a.납입보험료 * isnull(
	                                      case when a.납입방법 = '일시납' and b.보험사구분 = '생보' then 0.02 * 0.5 
										       else case when a.납입방법 = '일시납' and b.보험사구분 = '손보' then 0
											        else (select case when (구분2 = '저축' and isnull(a.세제적격,'N') = 'Y') or (구분2 = '저축' and a.납입기간 < 10) then 50/100. else isnull(구분5,0)/100. end 
			              				        from 공용코드(nolock) where 대표코드 = '07001' and a.상품종류 = 구분4) end end, 
								   0) ) */
								   0 as 환산P,
	   a.효율성적,

	    --조정환산 사용하는 사업단 : 0000008	미래라이프, 0002202	메가제이케이
		(case when c.사업단 = '0000000008' --,'0000002202')
		      then dbo.f_조정환산액_E(a.계약일자, a.제휴사, B.STR_RELATION2, a.상품종류, a.상품명, a.환산보험료, a.납입보험료,replace(replace(a.납입기간,'.',''),'년간',''), a.납입방법,  c.사업단, c.본부) 
		      else 0 
		      end) AS 조정환산액,

        convert(numeric(18,0),(case
                    when isnull(a.납입방법,'') = '월납'            then a.납입보험료
                    when isnull(a.납입방법,'') = '2월납'           then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/2 end)
                    when isnull(a.납입방법,'') = '6월납'           then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/6 end)
                    when isnull(a.납입방법,'') IN ('년납', '연납') then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/12 end)
                    when isnull(a.납입방법,'') = '일시납 '         then (case when isnull(납입보험료,0) = 0 then 0 else a.납입보험료/120 end)
                    else 0
               end)
        ) as 월납화보험료  -- 2025-03-17 추가

        , a.차량번호
		, c.사업단 as 사업단코드	, c.사업단명 as 사업단명
		, c.본부 as 본부코드	, c.본부명 as 본부명
		, c.지점 as 지점코드	, c.지점명 as 지점명
		, c.센터 as 센터코드	, c.센터명 as 센터명
		, c.팀   as 팀코드		, c.팀명   as 팀명
	    , a.비고+' '+isnull(a.구증권번호,'') as 비고,  a.초회납일, a.이체일자, 
		a.수금방법, a.납입방법,  
        a.계약자구분  --a.계약자휴대폰, a.계약자전화번호, a.계약자우편번호, a.계약자집주소, a.계약자직장우편번호, a.계약자직장주소, a.계약자직장전화, a.계약자이메일, 
        , a.피보험자구분--a.계약자우편물수령, a.피보험자휴대폰, a.피보험자전화번호, a.피보험자우편번호, a.피보험자집주소, a.피보험자직장우편번호, 
       -- a.피보험자직장주소, a.피보험자직장전화, a.피보험자이메일, a.피보험자우편물수령
		, b.NM_CODE as 보험사명, b.CD_CODE 보험사코드,  
		ISNULL(c.사업단명, '') + ' > ' + ISNULL(c.본부명, '') + ' > ' + ISNULL(c.지점명, '') + ' > ' + ISNULL(c.센터명, '')+ ' > ' + ISNULL(c.팀명, '') AS 조직명,
		ISNULL(d.사업단명, '') + ' > ' + ISNULL(d.본부명, '') + ' > ' + ISNULL(d.지점명, '') + ' > ' + ISNULL(d.센터명, '')+ ' > ' + ISNULL(d.팀명, '') AS GA_조직명,
		(CASE WHEN LEFT(a.제휴사,4) = 'ISR1' THEN '생보' ELSE '손보' END) AS 보험사구분,
		a.납입회차 as 경과회차,
        a.납입회차,a.최종납입월도,a.최종납입일자,
	    a.보류회차,
		0 as 연체회차,
		a.상태변경일자,a.본인가족여부,a.부활일자,a.지역,
		(case when a.계약등록구분='수납등록' then '수납등록' else '' end) 계약등록구분, a.수납적용일자,--a.최종입금일자,
		 a.등록자, a.수정자, a.시스템일자 ,
		'' as 자동차번호 ,
		a.이관계약, a.세제적격 ,a.계약상세상태,'IS139_'+A.계약상태 AS 상세상태분류,c.재직구분,a.구증권번호, a.DB계약적용여부
		,a.보종코드,a.보종상세 , isnull(a.간편등록일자,'') as 간편등록일자
  FROM 계약마스터_GA a(nolock) 
         left outer join sy_hrcode b(nolock) on a.제휴사 = b.CD_CODE and b.CL_CODE='IS01'
		 left outer join sy_hrcode b2(nolock) on a.계약상태 = b2.CD_CODE and b2.CL_CODE='IS139' 
		 left outer join 사원마스터V c(nolock) on a.수금사원코드 = c.사원코드 
		 left outer join 사원마스터V d(nolock) on a.모집사원코드 = d.사원코드 

	     --left outer join 계약마스터_자동차상세_GA e(nolock) on a.제휴사 = e.제휴사 and a.증권번호 = e.증권번호
		-- LEFT OUTER JOIN SY_HRCODE AS F(NOLOCK) ON A.제휴사 = F.CD_CODE
-- where 


   -- select * from 수수료환산규정   --f_조정환산액_E

-- 2019-04-16, 백지수과장, 제이케이멤버스퇴사사원은 업적에서 조회안되도록요청
-- 미래라이프(0000008)->수원본부(0002994)->인스파트너스수원(0002995)->A팀(0002996)
 --   isnull(c.팀,'') <> '0002996'
  


