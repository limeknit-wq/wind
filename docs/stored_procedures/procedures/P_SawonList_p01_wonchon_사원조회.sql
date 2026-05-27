
/*
-- 원천징수대상에서 FP조회
-- 작업일 : 2017.03.06
-- IC,Kim

2. 지사에서 원천징수대상FP를 선택할때 

재직, 퇴사, 총무, FP등의 직책은 관계가 없지만 
한번도 생보든 손보든 사용인코드를 등록한 적이 없는 사번은 추가할 수 없음.. 
본사는 다 등록할 수 있는 현재 상태로 두세요..)
*/
CREATE proc [dbo].[P_SawonList_p01_wonchon_사원조회]
 @조직권한  varchar(2)
,@점포코드  varchar(10)
,@사원코드  varchar(10)
,@사원명    varchar(20)
,@퇴직여부  varchar(1)
as
 

  set nocount on;

  if @퇴직여부 is null set @퇴직여부 = 'F'
  if @사원코드 is null set @사원코드 = ''
  if @사원명 is null   set @사원명 = ''

  if @조직권한 = '00' begin

			select	b.사원코드, b.사원명, b.직책코드, b.직책, b.재직여부,b.퇴직여부, b.퇴직일자, b.소속조직명, b.점포코드, b.점포명
					, b.본부, b.본부명, b.지사, b.지사명, b.지점, b.지점명, b.팀, b.팀명
					, b.이메일, case when isnull(b.휴대폰,'') = '' then c.휴대전화1+c.휴대전화2+c.휴대전화3 else b.휴대폰 end AS 휴대전화
					, b.주민번호, b.현주소1+' '+현주소2 AS 주소, b.입사일자 
					, D.최초협회등록일, CASE WHEN E.협회말소일자 = '99991231' THEN '' ELSE  E.협회말소일자 END AS 협회말소일자

			from	F_ORG_TopDown(@점포코드) a
					inner join 사원마스터V	b with(nolock) on a.점포코드 =  b.직상점포
					left outer join 사원_상세1	c with(nolock) on b.사원코드 = c.사원코드 
					LEFT OUTER JOIN ( SELECT 사원코드, MIN(협회등록일자) AS 최초협회등록일
									  FROM	 사원_생손보협회등록말소이력 with(nolock)
									  GROUP BY 사원코드) D ON B.사원코드 = D.사원코드
					LEFT OUTER JOIN 		(select 사원코드, MAX(CASE WHEN ISNULL(협회말소일자, '') = '' THEN '99991231' ELSE 협회말소일자 END) AS 협회말소일자
									 from 사원_생손보협회등록말소이력 with(nolock)
									 GROUP BY 사원코드
									 ) E ON D.사원코드 = E.사원코드
		
			where	a.회사코드 is not null 
			   and b.사원코드 like '%'+@사원코드+'%' 
			   and b.사원명 like '%'+@사원명+'%' 
			   and b.퇴직여부 like @퇴직여부+'%' 

			order by 사원코드	

   end

   else begin  -- 본사이하에서 작업할때....

   			select	b.사원코드, b.사원명, b.직책코드, b.직책, b.재직여부,b.퇴직여부, b.퇴직일자, b.소속조직명, b.점포코드, b.점포명
					, b.본부, b.본부명, b.지사, b.지사명, b.지점, b.지점명, b.팀, b.팀명
					, b.이메일, case when isnull(b.휴대폰,'') = '' then c.휴대전화1+c.휴대전화2+c.휴대전화3 else b.휴대폰 end AS 휴대전화
					, b.주민번호, b.현주소1+' '+현주소2 AS 주소, b.입사일자 
					, D.최초협회등록일, CASE WHEN E.협회말소일자 = '99991231' THEN '' ELSE  E.협회말소일자 END AS 협회말소일자

			from	F_ORG_TopDown(@점포코드) a
					inner join 사원마스터V	b with(nolock) on a.점포코드 =  b.직상점포
					left outer join 사원_상세1	c with(nolock) on b.사원코드 = c.사원코드 
					LEFT OUTER JOIN ( SELECT 사원코드, MIN(협회등록일자) AS 최초협회등록일
									  FROM	 사원_생손보협회등록말소이력 with(nolock)
									  GROUP BY 사원코드) D ON B.사원코드 = D.사원코드
					LEFT OUTER JOIN 		(select 사원코드, MAX(CASE WHEN ISNULL(협회말소일자, '') = '' THEN '99991231' ELSE 협회말소일자 END) AS 협회말소일자
									 from 사원_생손보협회등록말소이력 with(nolock)
									 GROUP BY 사원코드
									 ) E ON D.사원코드 = E.사원코드
		            
					left outer join ( select 사원코드,max(사용인코드) 사용인코드 from 사원_사용인코드 (nolock) group by 사원코드 ) G on b.사원코드 = G.사원코드

			where	a.회사코드 is not null 
			   and b.사원코드 like '%'+@사원코드+'%' 
			   and b.사원명 like '%'+@사원명+'%' 
			   and b.퇴직여부 like @퇴직여부+'%' 
			   and G.사원코드 is not null
			order by 사원코드	

   end


