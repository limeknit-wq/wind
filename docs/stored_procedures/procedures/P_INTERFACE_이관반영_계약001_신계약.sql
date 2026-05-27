/*
  -- Daily 신계약 이관 로직...
  use metTEST
  go

  
  0.  신계약은 => 삭제후 반영, 
      보유계약도 => 삭제후 반영,
	  계약상태이력은 => 상태미매칭시, insert 

  -- C01 정상이 아닌건 처리...
  1.   계약상태이력 =>  C01 이 아닌경우,  즉, 청철, 반송 인 경우,  오늘 금액에 (-1)을 곱한다.
  2.   보유계약에는  C01 이 아닌건만,  = 0  으로 처리해버린다.
    
  exec P_INTERFACE_이관반영_계약001_신계약

  select * from  신계약마스터 where 계약일자 like '201906%' and 보험사코드 ='ISR112' and 계약상태 <> 'C01'
  -- 434
  select * from  계약마스터 where 계약일자 like '201906%' and 보험사코드 ='ISR112' and 계약상태 <> 'C01'
  -- 445 

  검증
  1. 계약상태
   	select *  from 계약상태이력 where 보험사코드 = 'ISR112' and 시작일자 >='20190601' and 계약상태  <>'C01' and 비고 = '신계약업로드'

	select *   from 계약상태이력 where 증권번호 ='0012627455'   
	select * from 계약마스터 where 증권번호 ='0012627455'
	select * from INTERFACE_계약001_신계약 where 증권번호 ='0012627455' order by 파일명
*/
 

CREATE proc [dbo].[P_INTERFACE_이관반영_계약001_신계약]
as
 

set nocount on;

declare 
    @전일자         varchar(8) =  convert(varchar(8), getdate() -1 , 112),
	@계약년월       varchar(6),
	@계약전월       varchar(6) =  convert(varchar(6),dateadd(m,-1,getdate()),112) ,
	@작업파일일자   varchar(30) = 'CON_001_'+ convert(varchar(8), getdate() -1 , 112)   -- 'CON_001_'+'20190616'
	 

	set @계약년월 = left(@전일자,6)
	--set @작업파일일자 = 'CON_001_20190618'

 /*  
  
--- 계약상태값
 
10	청약입력중
20	청약심사        C01
30	정상            C01
40	업무처리중      C01
60	반송            C04
61	청약철회        C02
70	해약            C08
71	생존소멸
72	퇴직
73	만기            C06
79	우량단체환급
80	해지            C05
90	사고소멸        C14
91	사고소멸예정

   */ 

   
 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_계약001_신계약','Daily','신계약_Interface 반영','S','start'
   

   select 'ISR112' 보험사코드, 증권번호, '접수' 접수상태 , 수금설계사코드 as 모집사용인코드, b.사원코드 as 모집사원코드 
          --, case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 원보험료
		  , 월납초회보험료  as 원보험료 
		  , 월납초회보험료  as 실납입보험료
		  --, case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 실납입보험료 
		  --, case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 월납P
		  , 월납초회보험료  as 월납P
		  , 환산P1차 ,환산P1차 as MC_1차년도, 가입금액, 계약일자
		  , 상품명, convert(varchar(30),'') as 보종코드, convert(varchar(30),'') as 보종상세, 납입기간, 보험기간  
		  , case 납입주기 when '01' then '월납'
		                  when '02' then '2월납'
						  when '03' then '3월납'
						  when '06' then '6월납'
						  when '12' then '연납'
						  when '99' then '일시납' end 납입방법
          --,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 계약자구분
		  , '1' 계약자구분, 계약자명, 계약자주민번호 
		  , 휴대폰지역번호 as 계약자연락처, 휴대폰국번호 as 계약자연락처2, 휴대폰개별번호 as 계약자연락처3
		  , 휴대폰지역번호, 휴대폰국번호, 휴대폰개별번호
		  , 우편번호1+우편번호2 as 계약자우편번호, 기본주소, 기타주소 --- 주소 제대로 오는지 확인해볼것,
		  , '1' 주피보험자구분, 피보험자성명, 피보험자주민번호  
		  , 피보험자우편번호1+피보험자우편번호2 피보험자우편번호, 피보험자기본주소, 피보험자기타주소
		  , 이체희망일,  'C01' 계약상태, '001' 계약상세,  'Y' 계약반영여부  --, 'admin' 등록사원코드,getdate(),'admin',getdate()
   into #신계약마스터   -- drop table #신계약마스터 
	-- select 통화구분,*  --distinct 계약상태 
     from  metlife..INTERFACE_계약001_신계약 a
	  left outer join 사원_사용인코드 b on a.수금설계사코드 = b.사용인코드 and b.보험사코드 = 'ISR112'
   where 계약상태 in ('30','40','20' )  -- 정상, 계약계류 // 20 : 청약소멸 포함여부
    and 파일명 = @작업파일일자 -- and a.증권번호  ='0012627101'
	 -- 517


	   if not exists(select 1 from #신계약마스터) begin
	      return; -- 자료없으면, 종료,.
       end
	-- select * from INTERFACE_계약001_신계약 where  파일명 = 'CON_001_'+'20190606' and left(계약일자,6) ='201905'

/*
	 --select * from #신계약마스터 where 증권번호 ='0012626473'
	 --select * from INTERFACE_계약001_신계약 where  파일명 = 'CON_001_'+'20190617' and 증권번호 ='0012626473'

	 select 계약상태, count(*) from INTERFACE_계약001_신계약
	 group by 계약상태 
	 */
	  /*

	select 총보험료, 원환산보험료, 월납초회보험료, 환산P1차, 가입금액, 이체희망일, 선납여부, * 
	 from  INTERFACE_계약001_신계약 a 
	 where 파일명 = 'CON_001_'+'20190616' 
	 and 통화구분='USD'

	 
	select 계약상태, 총보험료, 원환산보험료, 월납초회보험료, 환산P1차, 가입금액, 이체희망일, 선납여부, * 
	 from  INTERFACE_계약001_신계약 a 
	 where 파일명 = 'CON_001_'+'20190616'  
	  and 계약상태 not  in ('30','40','20' )

	  select * from #신계약마스터
	   where 계약상태 in ('30','40','20' )


	  select * from #신계약마스터 where 계약일자 like '201906%'
	  
	  select * from #신계약마스터 where 계약일자 like '201905%'
	  */

	/* 검증  =====
	 select * from  INTERFACE_계약001_신계약 a where    파일명 = 'CON_001_'+'20190529' 
	 and 계약상태 in ('30','40','20'   )
	  and 계약일자 < '20190524'
	 order by 계약일자 desc


	select 계약상태, count(*) cnt
	  from  INTERFACE_계약001_신계약 a where    파일명 = 'CON_001_'+'20190529'
	group by 계약상태 

	 select * from  INTERFACE_계약001_신계약 a where 증권번호   in ('0012623064', '0012623068' )
     
	select *  
	  from  INTERFACE_계약001_신계약 a where    파일명 = 'CON_001_'+'20190529'
	  -- and 계약일자 = '20190521'
	   and 계약상태 in ('30','40','20' )

  select * from #신계약마스터

    */
	-- 1. 월납P 계산
	UPDATE	A
	SET	  월납P	= (CASE	납입방법	WHEN '월납'		THEN 원보험료
									WHEN '2월납'	THEN FLOOR(원보험료 / 2)
									WHEN '3월납'	THEN FLOOR(원보험료 / 3)
									WHEN '4월납'	THEN FLOOR(원보험료 / 4)
									WHEN '6월납'	THEN FLOOR(원보험료 / 6)
									WHEN '8월납'	THEN FLOOR(원보험료 / 8)
									WHEN '36회납'	THEN FLOOR(원보험료 / 36)
									WHEN '연납'		THEN FLOOR(원보험료 / 12)
									WHEN '년납'		THEN FLOOR(원보험료 / 12)
									WHEN '일시납'	THEN FLOOR(원보험료 / 100)
									ELSE 0 END)
	FROM	#신계약마스터 AS A
	 

	
	-- 3. 보종 Update
	UPDATE	A
	SET	 	보종코드 = ISNULL(P2.보종코드, '없음')
	FROM	#신계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE   A.보험사코드 = 'ISR112'  
	AND     ISNULL(P2.보종코드, '') NOT IN ('없음', '')

	-- select * from #신계약마스터 where 보종코드 =''

	-- 3-1. 보종코드 없는 경우 상품 및 코드 등록  => 업로드 결과조회에서, 상품보종 맞춰야함.
	/*INSERT INTO 상품보종마스터(보험사코드, 상품명, 보종코드, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	A.보험사코드, A.상품명, '없음', 'admin', GETDATE(), 'admin', GETDATE()
	FROM	#신계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE	ISNULL(P2.보종코드, '') IN ('없음', '')
	AND		ISNULL(A.상품명, '') <> ''
	AND		A.보험사코드 = 'ISR112'   
	AND		REPLACE(REPLACE(RTRIM(LTRIM(ISNULL(P2.상품명,''))), ' ', ''), ',', '') <> REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	GROUP BY A.보험사코드, A.상품명
	*/
	
  
	-- "접수"분 데이터 삭제후, INSERT 
	-- 0. 전월 자료, D-3일까지, 있으면, 전월거 삭제후 반영.
	if exists(select 'x' from #신계약마스터 where left(계약일자,6) = @계약전월 ) begin
	   
	   DELETE   FROM 신계약마스터 WHERE 계약일자 LIKE @계약전월+'%' AND 보험사코드 = 'ISR112' AND 접수상태 = '접수'	   
	   DELETE   FROM 신계약마스터 WHERE 계약일자 LIKE @계약년월+'%' AND 보험사코드 = 'ISR112' AND 접수상태 = '접수'
	   
	end
	else begin  -- 당월것만 삭제...	
	   set @계약전월 = @계약년월 -- 전월자료 없으면, 현재월로 셋팅...   
	   DELETE   FROM 신계약마스터 WHERE 계약일자 LIKE @계약년월+'%' AND 보험사코드 = 'ISR112' AND 접수상태 = '접수'
    end
	
	-- DELETE   FROM 신계약마스터 WHERE 계약일자 LIKE '201906%' AND 보험사코드 = 'ISR112' AND 접수상태 = '접수'

	INSERT INTO 신계약마스터(보험사코드, 증권번호, 접수상태, 모집인사용인코드, 모집인사원코드
			,원보험료, 실납입보험료, 월납P, 월납환산P, 보험사환산P_1차년도, MC_1차년도, 보험가입금액, 계약일자
			,상품명, 보종코드, 보종상세, 납입기간 --, 납입기간종류,
			, 보험기간 --, 보험기간종류
			--,연금개시연령
			, 납입방법  --(= 납입주기 )
			,계약자구분, 계약자명,  계약자주민번호  
			,계약자연락처, 계약자연락처2, 계약자연락처3
			,계약자휴대폰번호, 계약자휴대폰번호2, 계약자휴대폰번호3
			, 계약자우편번호, 계약자주소, 계약자상세주소
			,주피보험자구분, 주피보험자,  주피보험자주민번호  
			,주피보험자우편번호, 주피보험자주소, 주피보험자상세주소
			,이체일 --, 본인계약정보, 갱신여부	, 모바일계약여부, 비고
			,계약상태, 계약상세상태
			,계약반영여부, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
   select   보험사코드, 증권번호, 접수상태, 모집사용인코드, 모집사원코드
			,원보험료, 실납입보험료, 월납P, 환산P1차, 환산P1차, MC_1차년도, 가입금액, 계약일자
			,상품명, 보종코드, 보종상세, 납입기간 --, 납입기간종류,
			, 보험기간 --, 보험기간종류
			--,연금개시연령
			, 납입방법  --(= 납입주기 )
			,계약자구분, 계약자명,  계약자주민번호  
			,계약자연락처, 계약자연락처2, 계약자연락처3
			, 휴대폰지역번호, 휴대폰국번호, 휴대폰개별번호
			, 계약자우편번호, 기본주소, 기타주소
			,주피보험자구분, 피보험자성명,  피보험자주민번호  
			,피보험자우편번호, 피보험자기본주소, 피보험자기타주소
			,이체희망일 --, 본인계약정보, 갱신여부	, 모바일계약여부, 비고
			,계약상태, 계약상세 
			,계약반영여부
            ,'admin',getdate(),'admin',getdate()
     from #신계약마스터 AS A
	 -- where not exists(select 'x' from 신계약마스터 where 보험사코드 = A.보험사코드 and 증권번호 = A.증권번호 )
	  
	 -- select * from 신계약마스터 where    계약일자 LIKE '201905%' AND 보험사코드 = 'ISR112' AND 접수상태 = '접수'
	  

  --#########  보유계약 등록
  
	   --- 보유계약 자료 처리를 위해 -------------------------------------------------
       select 보험사코드, 증권번호 , 계약일자
         into #tmp_전일보유계약  --  drop table #tmp_전일보유계약
         from 계약마스터 where left(계약일자,6) in (@계약전월,@계약년월)  AND 보험사코드 ='ISR112' 
       -- select * from #tmp_전일보유계약
 
  -- select * from 계약마스터_보유계약v where 계약일자 like '201905%' and 보험사코드 = 'ISR112'
 /*
 '30','40','20' 
 
   select  계약상태,count(*) from  INTERFACE_계약001_신계약
   where  파일명 = 'CON_001_'+'20190609'
    group by 계약상태
   20 - 청약소멸
   30 - 정상
   40 - 계약계류
   60 - 실효 (반송철회취소)
   61 - 반송철회취소
   70 - 해약 
 
   select  계약상태,* from  INTERFACE_계약001_신계약
   where  파일명 = 'CON_001_'+'20190609'
     and 계약상태 ='20'
 */
      select 'ISR112' 보험사코드, 증권번호, '접수' 접수상태 
          , 계약일자, 계약일자 보험개시일자, '' 계약구분 
          , 가입금액
          , 수금설계사코드 as 모집사용인코드,   b.사원코드 as 모집사원코드 
		  , 수금설계사코드 as 수금사용인코드,   b.사원코드 as 수금사원코드
		  , 수금설계사코드 as 관리인사용인코드, b.사원코드 as 관리사원코드 
          , 월납초회보험료 as 초회보험료      -- case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 원보험료 
		  , 월납초회보험료 as 원보험료  -- case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 실납입보험료 
		  , 월납초회보험료 as 실보험료
		  , 월납초회보험료 as 월납P         -- case when 통화구분='USD' then  convert(int,substring(convert(varchar,월납초회보험료), 1,len(월납초회보험료)-2)) else 월납초회보험료 end as 월납P
		  , 환산P1차 
		  , 환산P1차 as 보험사환산P_1차년도
		  , 환산P1차 as 보험사환산P_2차년도
		  , 환산P1차 as 보험사환산P_3차년도
		  , 환산P1차 as MC_1차년도
		  , 환산P1차 as MC_2차년도
		  , 환산P1차 as MC_3차년도
		  , 상품명, convert(varchar(30),'') as 보종코드, convert(varchar(30),'') as 보종상세, 납입기간, 보험기간  
		  , case 납입주기 when '01' then '월납'
		                  when '02' then '2월납'
						  when '03' then '3월납'
						  when '06' then '6월납'
						  when '12' then '연납'
						  when '99' then '일시납' end 납입방법
          --,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 계약자구분
		  , '1' 계약자구분, 계약자명, 계약자주민번호 
		  , 휴대폰지역번호 as 계약자휴대폰번호, 휴대폰국번호 as 계약자휴대폰번호2, 휴대폰개별번호 as 계약자휴대폰번호3
		  --, 휴대폰지역번호, 휴대폰국번호, 휴대폰개별번호
		  , 우편번호1+우편번호2 as 계약자우편번호, 기본주소 as 계약자주소1, 기타주소 as 계약자주소2  --- 주소 제대로 오는지 확인해볼것,
		  , '1' 주피보험자구분, 피보험자성명 as 주피보험자명, 피보험자주민번호 as 주피보험자주민번호  
		  , 피보험자우편번호1+피보험자우편번호2 피보험자우편번호, 피보험자기본주소 as 주피보험자주소, 피보험자기타주소 as  주피보험자상세주소
		  , 이체희망일, left(계약일자,6) 최종납입월도, 계약일자 as 최종납입일, 1 최종납입회차, 1 조정율,
		  --  'C01' 계약상태,
		   case when 계약상태 in ('20','30','40') then 'C01'   -- 정상
		        when 계약상태 in ('61','60') then 'C02'                -- 청약철회 C02
		        --when 계약상태 in ('60') then 'C04'                -- 반송 C04				
		        else 'C02' 
           end 계약상태,
		    case when 계약상태 in ('20','30','40') then '001' 
		        else '' 
           end 계약상세상태
		  , 계약상태 as 원수사계약상태 
		  -- '001' 계약상세,  
		  ,'Y' 계약반영여부  --, 'admin' 등록사원코드,getdate(),'admin',getdate()
		  , 납입기간 as 납기코드, '' 납입기간종류 
		  , '' 보험기간종류, 'N' 모바일계약여부
		    , 'admin' 등록사원코드,getdate() 등록일자,'admin' 수정사원코드,getdate() 수정일자  
	  into #계약마스터 --   drop table #계약마스터
	-- select * -- distinct a.계약상태
     from  metlife..INTERFACE_계약001_신계약 a
	  left outer join 사원_사용인코드 b on a.수금설계사코드 = b.사용인코드 and b.보험사코드 = 'ISR112'
   where  파일명 = @작업파일일자
	 
	-- 3. 보종 Update
	UPDATE	A
	SET	  	보종코드 = ISNULL(P2.보종코드, '없음')
	FROM	#계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터 AS P2
	ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE   A.보험사코드 = 'ISR112'  
	AND     ISNULL(P2.보종코드, '') NOT IN ('없음', '')
 

	  -- 당월 (전월) 보유계약 삭제 

	  -- DELETE  from 계약마스터 WHERE left(계약일자,6) in (@계약전월, @계약년월) AND 보험사코드 ='ISR112' 

	   -- 기자료 Update
	   Update a 
	      set  -- select
		      계약상태 = b.계약상태 
		     ,계약상태_원수사 = b.원수사계약상태
			 ,납입주기 = b.납입방법
			 ,보종코드 = b.보종코드
			 ,초회보험료             = case when b.계약상태 = 'C01' then b.초회보험료          else 0 end
			 ,원보험료               = case when b.계약상태 = 'C01' then b.원보험료            else 0 end
			 ,실보험료				 = case when b.계약상태 = 'C01' then b.실보험료			   else 0 end
			 ,월납P				     = case when b.계약상태 = 'C01' then b.월납P			   else 0 end
			 ,월납환산P				 = case when b.계약상태 = 'C01' then b.환산P1차  		   else 0 end
			 ,보험사환산P_1차년도	 = case when b.계약상태 = 'C01' then b.보험사환산P_1차년도 else 0 end
			 ,보험사환산P_2차년도	 = case when b.계약상태 = 'C01' then b.보험사환산P_2차년도 else 0 end
			 ,보험사환산P_3차년도	 = case when b.계약상태 = 'C01' then b.보험사환산P_3차년도 else 0 end
			 ,환산P_1차년도			 = case when b.계약상태 = 'C01' then b.보험사환산P_1차년도 else 0 end
			 ,환산P_2차년도			 = case when b.계약상태 = 'C01' then b.보험사환산P_2차년도 else 0 end
			 ,환산P_3차년도			 = case when b.계약상태 = 'C01' then b.보험사환산P_3차년도 else 0 end
			 ,MC_1차년도			 = case when b.계약상태 = 'C01' then b.MC_1차년도		   else 0 end
			 ,MC_2차년도			 = case when b.계약상태 = 'C01' then b.MC_2차년도		   else 0 end
			 ,MC_3차년도			 = case when b.계약상태 = 'C01' then b.MC_3차년도		   else 0 end

			 , 계약자명 = b.계약자명 
			 , 계약자주민번호 = b.계약자주민번호  
			 , 주피보험자명       = b.주피보험자명 
			 , 주피보험자주민번호 = b.주피보험자주민번호
		 from 계약마스터 a
		 inner join #계약마스터 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
		 
	   -- 없는거 Insert 
        INSERT INTO 계약마스터(보험사코드, 증권번호, 계약일자, 보험개시일자, 계약구분, 보종코드, 상품명
			,납입주기, 보험가입금액
			
			,초회보험료
			,원보험료
			,실보험료
			,월납P
			,월납환산P
			,보험사환산P_1차년도
			,보험사환산P_2차년도
			,보험사환산P_3차년도
			,환산P_1차년도
			,환산P_2차년도
			,환산P_3차년도
			,MC_1차년도
			,MC_2차년도
			,MC_3차년도
			
			,모집사용인코드, 모집사원코드, 수금사용인코드, 수금사원코드, 관리인사용인코드, 관리사원코드
			,계약자구분, 계약자명, 계약자주민번호, 계약자휴대폰번호, 계약자휴대폰번호2, 계약자휴대폰번호3
			,계약자우편번호, 계약자주소1, 계약자주소2
			,주피보험자구분, 주피보험자명, 주피보험자주민번호  
			,주피보험자우편번호, 주피보험자주소, 주피보험자상세주소  
			, 이체일자 --, 접수상태, 비고
			,최종납입월도, 최종납입일, 최종납입회차, 조정율
			,계약상태_원수사, 계약상태, 계약상세상태 
			,납기코드, 납입기간종류, 보험기간, 보험기간종류, 모바일계약여부
			,등록사원코드, 등록일자, 수정사원코드, 수정일자) 
	  select
            보험사코드, 증권번호, 계약일자, 계약일자 보험개시일자, '' 계약구분,보종코드, 상품명
           , 납입방법, 가입금액
		   -- 정상이 아닌건 처리...
		   , case when A.계약상태 = 'C01' then 원보험료 else 0 end as 초회보험료
		   , case when A.계약상태 = 'C01' then 원보험료 else 0 end as 원보험료
		   , case when A.계약상태 = 'C01' then 원보험료 else 0 end as 실보험료
		   , case when A.계약상태 = 'C01' then 월납P    else 0 end as 월납P  
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 환산P1차
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_1차년도
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_2차년도
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_3차년도
           , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_1차년도
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_2차년도
		   , case when A.계약상태 = 'C01' then 환산P1차 else 0 end as 보험사환산P_3차년도
		   , case when A.계약상태 = 'C01' then MC_1차년도 else 0 end as MC_1차년도 
		   , case when A.계약상태 = 'C01' then MC_1차년도 else 0 end as MC_2차년도 
		   , case when A.계약상태 = 'C01' then MC_1차년도 else 0 end as MC_3차년도
		   
		   , 모집사용인코드, 모집사원코드 , 모집사용인코드 as 수금사용인코드, 모집사원코드 as 수금사원코드,  모집사용인코드 as 관리인사용인코드, 모집사원코드 as 관리사원코드
		   , 계약자구분, 계약자명, 계약자주민번호, 계약자휴대폰번호, 계약자휴대폰번호2, 계약자휴대폰번호3
           , 계약자우편번호,  계약자주소1, 계약자주소2
		   , 주피보험자구분, 주피보험자명, 주피보험자주민번호 
		   , 피보험자우편번호,  주피보험자주소,   주피보험자상세주소
		   , 이체희망일, left(계약일자,6) 최종납입월도, 계약일자 as 최종납입일, 1 최종납입회차, 1 조정율
		   , '' 원수사계약상태,  계약상태,  계약상세상태   
		   , 납기코드, '' 납입기간종류 
		   , 보험기간, '' 보험기간종류, 'N' 모바일계약여부
		    , 'admin' 등록사원코드,getdate() 등록일자,'admin' 수정사원코드,getdate() 수정일자  
	   from #계약마스터 A 
	   where not exists( select 'x' from 계약마스터 where 보험사코드 ='ISR112' and 증권번호 = A.증권번호 )
	   


	  -- where not exists(select 'x' from 계약마스터 where 보험사코드 = A.보험사코드 and 증권번호 = A.증권번호 )
	   
	   -- select 최종납입월도,* from 계약마스터 where  증권번호 ='0012533248'  
	   -- 보험사코드 ='isr112' and 최종납입월도 is null
	   
 -- 1. 계약마스터_피보험자  ------------------------------------------------------
  	DELETE	A   
	FROM  계약마스터_피보험자 AS A
	INNER JOIN
			#tmp_전일보유계약 AS B
	  ON		A.보험사코드 = B.보험사코드
	  AND		A.증권번호 = B.증권번호 


	-- 11-2. 계약마스터_피보험자 계약자 DATA INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3, 메모
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'1' AS 고객구분
			,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,계약자명 AS 피보험자명
			,계약자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분
			, 계약자휴대폰번호
			, 계약자휴대폰번호2
			, 계약자휴대폰번호3
			,'' AS 메모
			,'admin' AS 등록사원코드
			,GETDATE() AS 등록일자
			,'admin' AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#계약마스터
	WHERE	ISNULL(계약자명, '') <> ''
	 

	

	-- 11-4. 계약마스터_피보험자 피보험자 DATA INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분 
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'2' AS 고객구분
			,(CASE WHEN LEN(주피보험자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,주피보험자명 
			,주피보험자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분  
			,'admin' AS 등록사원코드
			,GETDATE() AS 등록일자
			,'admin' AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#계약마스터
	WHERE	ISNULL(주피보험자명, '') <> ''
------------------------------------------------------------------------------------------------------


	-- 12. 계약상태이력
	-- 12-1. 1회차 "정상" 이력 데이터 존재 시 (성적 부분만) UPDATE
	UPDATE	A
	SET	 -- select 
	    	납입보험료              = case when B.계약상태 = 'C01' then B.원보험료            else   (-1)*B.원보험료             end
			,실납입보험료           = case when B.계약상태 = 'C01' then B.실보험료			  else   (-1)*B.실보험료			 end
			,보험사환산P_1차년도    = case when B.계약상태 = 'C01' then B.보험사환산P_1차년도 else   (-1)*B.보험사환산P_1차년도  end
			,보험사환산P_2차년도    = case when B.계약상태 = 'C01' then B.보험사환산P_2차년도 else   (-1)*B.보험사환산P_2차년도  end
			,보험사환산P_3차년도    = case when B.계약상태 = 'C01' then B.보험사환산P_3차년도 else   (-1)*B.보험사환산P_3차년도  end
			,환산P_1차년도          = case when B.계약상태 = 'C01' then B.보험사환산P_1차년도 else   (-1)*B.보험사환산P_1차년도  end
			,환산P_2차년도          = case when B.계약상태 = 'C01' then B.보험사환산P_2차년도 else   (-1)*B.보험사환산P_2차년도  end
			,환산P_3차년도          = case when B.계약상태 = 'C01' then B.보험사환산P_3차년도 else   (-1)*B.보험사환산P_3차년도  end
			,MC_1차년도             = case when B.계약상태 = 'C01' then B.MC_1차년도		  else	 (-1)*B.MC_1차년도			 end
			,MC_2차년도             = case when B.계약상태 = 'C01' then B.MC_1차년도		  else	 (-1)*B.MC_1차년도			 end
			,MC_3차년도             = case when B.계약상태 = 'C01' then B.MC_1차년도		  else	 (-1)*B.MC_1차년도			 end
			,수정사원코드 = 'admin'
			,수정일자 = GETDATE()
	FROM	계약상태이력 AS A
	INNER JOIN
			#계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	and     A.회차 = 1
	and     A.계약상태 = B.계약상태  -- c01
	
	
	  -- 12-2. 기존 상태이력의 종료일자 수정 , 기존 정상인데, 청철이 들어왔을때...처리..날짜 처리...

         UPDATE A
            SET -- select A.증권번호, A.계약상태, B.계약상태,
			 종료일자 = CONVERT(VARCHAR(8),DATEADD(DAY,-1,getdate()) ,112)
           FROM 계약상태이력 A
		    inner join #계약마스터 B on A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드
            where A.계약상태 <> b.계약상태 
			 and A.계약상태 = 'C01' 
			 and A.회차 = 1
			  
	-- 12-2. 1회차 "정상" 이력 데이터가 없는 경우 INSERT
	INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 회차
			,계약상태, 계약상세상태, 납입보험료, 실납입보험료
			,보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			,MC_1차년도, MC_2차년도, MC_3차년도
			,비고, 등록사원코드, 등록일자, 수정사원코드, 수정일자)

	SELECT	보험사코드
			,증권번호
			,계약일자 AS 시작일자
			,'99991231' AS 종료일자
			,1 AS 회차
			, 계약상태
			,계약상세상태
			,case when 계약상태 = 'C01' then 원보험료 else 원보험료*-1 end AS 납입보험료
			,case when 계약상태 = 'C01' then 실보험료 else 실보험료*-1 end
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 보험사환산P_1차년도
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 보험사환산P_2차년도
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 보험사환산P_3차년도
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 환산P_1차년도
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 환산P_2차년도
			,case when 계약상태 = 'C01' then 보험사환산P_1차년도 else 보험사환산P_1차년도*-1 end  AS 환산P_3차년도
			,case when 계약상태 = 'C01' then MC_1차년도 else MC_1차년도*-1 end AS MC_1차년도
			,case when 계약상태 = 'C01' then MC_1차년도 else MC_1차년도*-1 end AS MC_2차년도
			,case when 계약상태 = 'C01' then MC_1차년도 else MC_1차년도*-1 end AS MC_3차년도
			,'신계약업로드' AS 비고
			,'admin' AS 등록사원코드
			,GETDATE() AS 등록일자
			,'admin' AS 수정사원코드
			,GETDATE() AS 수정일자
	-- into #tmp_계약상태이력
	FROM	#계약마스터 AS A
	WHERE	not EXISTS (
							SELECT	'X'
							FROM	계약상태이력
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		회차 = 1
							and     계약상태 = A.계약상태
						) 



   --select * from 계약상태이력  where 증권번호 ='0012626654'
   
  -- select * from 계약마스터  where 증권번호 ='0012626654'



    
	-- 13. 수금 이력
	-- 13-1. 수금업로드 1회 납입 데이터가 있는 경우 UPDATE
	/*UPDATE	A
	SET		보험료			= B.원보험료
			,입금보험료		= B.실보험료
			,최종월도		= LEFT(B.계약일자, 6)
			,최종입금일		= B.계약일자
			,수정사원코드	= 'admin'
			,수정일자		= GETDATE()
			*/

			
 -- 3. 수금업로드 삭제	  
 /*
	delete A
	FROM	계약_수금업로드 AS A
	INNER JOIN
			#tmp_전일보유계약 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입회차 = 1

	-- 13-2. 수금업로드 1회 납입 데이터가 없는 경우 INSERT
	INSERT INTO 계약_수금업로드(업적년월, 보험사코드, 증권번호, 납입회차, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			,등록사원코드, 수정사원코드)
	SELECT	LEFT(계약일자, 6) AS 업적년월
			,보험사코드
			,증권번호
			,1 AS 납입회차
			, convert(varchar(8), getdate(), 112) AS 수금반영일자
			,원보험료 AS 보험료
			,실보험료 AS 입금보험료
			,LEFT(계약일자, 6) AS 최종월도
			,계약일자 AS 최종입금일
			,'admin' AS 등록사원코드
			,'admin' AS 수정사원코드
	FROM	#계약마스터 AS A
	*/
	/*WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금업로드
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = 1
						)
 */
	-- 13-3. 수금마스터 1회 납입 데이터가 있는 경우 UPDATE
	/*UPDATE	A
	SET	 	보험료			= B.원보험료
			,입금보험료		= B.실보험료
			,최종월도		= LEFT(B.계약일자, 6)
			,최종입금일		= B.계약일자
			,수정사원코드	= 'admin'
			,수정일자		= GETDATE()
   */
   Delete A
	FROM	계약_수금마스터 AS A
	INNER JOIN
			#tmp_전일보유계약 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	 WHERE	A.납입회차 = 1

	 -- 정상인것만 수납반영...
	-- 13-4. 수금마스터 1회 납입 데이터가 없는 경우 INSERT
	INSERT INTO 계약_수금마스터(업적년월, 보험사코드, 증권번호, 납입회차, 수금인사번,수금인사용인, 수금반영일자, 보험료, 입금보험료, 최종월도, 최종입금일
			,등록사원코드, 수정사원코드)
	SELECT	LEFT(계약일자, 6) AS 업적년월
			,보험사코드
			,증권번호
			,1 AS 납입회차
			,수금사원코드 
			,수금사용인코드
			,계약일자 as 수금반영일자
			,원보험료 AS 보험료
			,실보험료 AS 입금보험료
			,LEFT(계약일자, 6) AS 최종월도
			,계약일자 AS 최종입금일
			,'admin' AS 등록사원코드
			,'admin' AS 수정사원코드
	FROM	#계약마스터 AS A
	where 계약상태 = 'C01'  -- 정상건만 반영..

	/*WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = 1
						)
  */



	-- 14. 수수료공유자
	-- 14-1. 모집자 데이터가 이미 있는 경우 (사원 정보만) UPDATE
	 /*

	UPDATE	A
	SET		사원코드 = 모집인사원코드 -- 모집설계사코드1
			,수금사원코드 = 모집인사원코드 -- 모집설계사코드1
			,수정자 = 'admin'
			,수정일자 = GETDATE()
	FROM	수수료공유자 AS A
	INNER JOIN
			#계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.모집자구분 = '1'
	*/

	select * 
	  into #tmp_inter_수수료공유자  -- drop table #tmp_inter_수수료공유자
	  from metlife..INTERFACE_계약001_신계약 as a
     where --계약상태  in ('30','40','20' )  -- 정상인것만
       파일명 = @작업파일일자

    -- select * from #tmp_inter_수수료공유자

    -- 당월 기자료 삭제.
	delete a  from 수수료공유자 a
	  inner join #tmp_전일보유계약 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
	   
	-- 수수료공유자1
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	select	'ISR112' as 보험사코드, 증권번호, b.사원코드, b.사원코드, '4' as 공유구분 -- FP
			,수당배분율1 * 100 AS 공유율, '1' as 모집자구분, '' as 비고
			,'admin' as 등록사원코드, getdate() as 등록일자, 'admin' as 수정사원코드, getdate() as 수정일자
	from	#tmp_inter_수수료공유자 as a
	inner join
			사원_사용인코드 as b
	on		b.보험사코드 = 'ISR112'
	and		a.모집설계사코드1 = b.사용인코드
	where	isnull(모집설계사코드1, '') <> ''
	  and		not exists (
						SELECT	'X'
						FROM	수수료공유자
						WHERE	보험사코드 = 'ISR112'
						AND		증권번호 = A.증권번호
						AND		모집자구분 = '1'
			)  

	-- 수수료공유자2
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	select	'ISR112' as 보험사코드, 증권번호, b.사원코드, b.사원코드, '4' as 공유구분 -- FP
			,수당배분율2 * 100 AS 공유율, '2' as 모집자구분, '' as 비고
			,'admin' as 등록사원코드, getdate() as 등록일자, 'admin' as 수정사원코드, getdate() as 수정일자
	from	#tmp_inter_수수료공유자 as a
	inner join
			사원_사용인코드 as b
	on		b.보험사코드 = 'ISR112'
	and		a.모집설계사코드2 = b.사용인코드
	where	isnull(모집설계사코드2, '') <> ''
	 and		not exists (
						SELECT	'X'
						FROM	수수료공유자
						WHERE	보험사코드 = 'ISR112'
						AND		증권번호 = A.증권번호
						AND		모집자구분 = '2'
			) 

	-- 수수료공유자3
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	select	'ISR112' as 보험사코드, 증권번호, b.사원코드, b.사원코드, '4' as 공유구분 -- FP
			,수당배분율3 * 100 AS 공유율, '3' as 모집자구분, '' as 비고
			,'admin' as 등록사원코드, getdate() as 등록일자, 'admin' as 수정사원코드, getdate() as 수정일자
	from	#tmp_inter_수수료공유자 as a
	inner join
			사원_사용인코드 as b
	on		b.보험사코드 = 'ISR112'
	and		a.모집설계사코드3 = b.사용인코드
	where	isnull(모집설계사코드3, '') <> ''
	and		not exists (
						SELECT	'X'
						FROM	수수료공유자
						WHERE	보험사코드 = 'ISR112'
						AND		증권번호 = A.증권번호
						AND		모집자구분 = '3'
			)

	-- 수수료공유자4
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	select	'ISR112' as 보험사코드, 증권번호, b.사원코드, b.사원코드, '4' as 공유구분 -- FP
			,수당배분율4 * 100 AS 공유율, '4' as 모집자구분, '' as 비고
			,'admin' as 등록사원코드, getdate() as 등록일자, 'admin' as 수정사원코드, getdate() as 수정일자
	from	#tmp_inter_수수료공유자 as a
	inner join
			사원_사용인코드 as b
	on		b.보험사코드 = 'ISR112'
	and		a.모집설계사코드4 = b.사용인코드
	where	isnull(모집설계사코드4, '') <> ''
	and		not exists (
						SELECT	'X'
						FROM	수수료공유자
						WHERE	보험사코드 = 'ISR112'
						AND		증권번호 = A.증권번호
						AND		모집자구분 = '4'
			)

	-- 수수료공유자5
	INSERT INTO 수수료공유자(보험사코드, 증권번호, 사원코드, 수금사원코드, 공유구분, 공유율, 모집자구분, 비고
			,등록자, 시스템일자, 수정자, 수정일자)
	select	'ISR112' as 보험사코드, 증권번호, b.사원코드, b.사원코드, '4' as 공유구분 -- FP
			,수당배분율5 * 100 AS 공유율, '4' as 모집자구분, '' as 비고
			,'admin' as 등록사원코드, getdate() as 등록일자, 'admin' as 수정사원코드, getdate() as 수정일자
	from	#tmp_inter_수수료공유자 as a
	inner join
			사원_사용인코드 as b
	on		b.보험사코드 = 'ISR112'
	and		a.모집설계사코드5 = b.사용인코드
	where	isnull(모집설계사코드5, '') <> ''
	and		not exists (
						SELECT	'X'
						FROM	수수료공유자
						WHERE	보험사코드 = 'ISR112'
						AND		증권번호 = A.증권번호
						AND		모집자구분 = '5'
			)



/*


 select * from 신계약마스터 where 증권번호 ='0012594762'
 
 select * from  INTERFACE_계약001_신계약
 select * from INTERFACE_계약002_보유계약 

 select * from INTERFACE_계약003_입금리스트_수금 
 select * from INTERFACE_계약004_실효및연체정보 
 select * from INTERFACE_계약005_태아등재건 
 select * from INTERFACE_수수료005_모집성적  
 select * from INTERFACE_수수료011_사용인코드 

 select * from sy_hrcode where CL_CODE like 'IN%'

 */

  
  /*

  update a
    set  -- select  b.*,
	    원보험료   = case when a.계약상태 = 'C01' then b.보험료 else 0 end ,
		실보험료   = case when a.계약상태 = 'C01' then b.보험료 else 0 end ,
		월납P      = case when a.계약상태 = 'C01' then b.보험료 else 0 end ,
		월납환산P  = case when a.계약상태 = 'C01' then b.mc  else 0 end , 
	    mc_1차년도 = case when a.계약상태 = 'C01' then b.mc  else 0 end ,
        MC_2차년도 = case when a.계약상태 = 'C01' then b.mc  else 0 end ,
		MC_3차년도 = case when a.계약상태 = 'C01' then b.mc  else 0 end
   from 계약마스터 a
    inner join Met_JEO.dbo.tmp_MC b on a.증권번호 = b.증권번호 
  where a.보험사코드 ='ISR112' 
    and b.계약상태 = (case when a.계약상태 = 'C01' then 1 else 4 end )  
	                       
	                       
    --and a.증권번호 ='0012630796'

  update a
    set --	select
	  mc_1차년도 = b.mc , 월납환산P = b.mc, 보험사환산P_1차년도 = b.mc  
	 , 월납P = b.보험료,  원보험료=b.보험료, 실납입보험료 = b.보험료
   from 신계약마스터 a
    inner join Met_JEO.dbo.tmp_MC b on a.증권번호 = b.증권번호 
  where a.보험사코드 ='ISR112'
   and b.계약상태 = 1 
   and a.계약일자 >= '20190601'

  update a
     set -- select b.*,
	     보험사환산P_1차년도 = b.mc,
	     보험사환산P_2차년도 = b.mc,
		 MC_1차년도 = b.mc,
		 MC_2차년도 = b.mc,
		 환산P_1차년도=b.mc,
		 환산P_2차년도=b.mc
     from 계약상태이력 a
     inner join Met_JEO.dbo.tmp_MC b on a.증권번호 = b.증권번호 
    where a.보험사코드 ='ISR112'
      and b.계약상태 = (case when a.계약상태 = 'C01' then 1 else 4 end )  
  --  where 증권번호 ='0012627101'

  -- select * from 신계약마스터 where 증권번호 ='0012627101'

 --  select * from tmp_MC매칭 where 증권번호 ='0012627455'
 */
  if @계약년월 = @계약전월   -- 당월것만...
     EXEC P_MonthlySalesRpt_랭킹성적재마감 @계약년월,'ADMIN';
  else begin
     EXEC P_MonthlySalesRpt_랭킹성적재마감 @계약전월,'ADMIN';
	 EXEC P_MonthlySalesRpt_랭킹성적재마감 @계약년월,'ADMIN';
  end 

  
 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_INTERFACE_이관반영_계약001_신계약','Daily','신계약_Interface 반영','E','END'
   
