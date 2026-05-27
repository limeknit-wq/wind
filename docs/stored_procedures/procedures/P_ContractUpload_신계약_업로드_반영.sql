 
-- =============================================
-- Author:		 
-- Create date: 2016.03.17
-- Description:	신계약업로드 이관

/*
select * from 신계약마스터 
 
 truncate table 신계약마스터
*/
-- exec P_ContractUpload_신계약_업로드_반영 '20200129',  'ISR209', '접수', 'admin'

-- exec P_ContractUpload_신계약_업로드_반영 '20201110',  'ISR202', '정산', 'admin'
-- =============================================
 

CREATE PROCEDURE [dbo].[P_ContractUpload_신계약_업로드_반영](
	 @작업일자		   VARCHAR(8) = ''
	--,@신계약_업적년월  varchar(6) = ''
	,@보험사코드	   VARCHAR(15) = ''
	,@접수상태		   VARCHAR(10) = ''
	,@등록사원코드	   VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	declare @상품코드  numeric(18,0)=0,
	        @현재일자  varchar(8)

	 SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);  
	SELECT @보험사코드	= ISNULL(@보험사코드, '')
	
   -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = @등록사원코드
			, @A_작업명   varchar(200) = '신계약업로드 최종반영 ==> 작업일자='+@작업일자+' 보험사='+@보험사코드 

    exec P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0,'신계약', @Rtn_일련번호 output   



	-- 정산자료반영일때는 ==> 갱신건 삭제해주기..===================================================
	if @접수상태 = '정산' begin

	    select a.보험사코드, a.증권번호, a.계약일자
		 into #tmp_정산_삭제건
		 from 신계약마스터 a(nolock)
		   inner join 계약마스터 b(nolock) on a.보험사코드 = b.보험사코드 and a.증권번호  = b.증권번호 
		where  a.작업일자    = @작업일자  
	     AND   a.보험사코드  = @보험사코드 
	     AND   a.접수상태    = @접수상태 
		 and   left(a.계약일자,4) <> left(b.계약일자,4)

		 delete a from 신계약마스터 a 
		    inner join #tmp_정산_삭제건 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
		  where   a.작업일자    = @작업일자  
	        AND   a.보험사코드  = @보험사코드 
	        AND   a.접수상태    = @접수상태 

	end


	/*
	select * from 신계약마스터 where 계약일자 like '201911%'

	select * from 상품보종마스터
	select * from 상품코드 where 상품명 ='(무)KDB든든한인생플랜유니버셜종신보험'

	select * from 사원_사용인코드 where 사용인코드 ='1299832'
	*/

	/* 계약 업로드 데이터 일괄 업데이트 */
	-- 1. 모집인사원코드 Update
	UPDATE	A
	  SET	모집인사원코드 = B.사원코드
	FROM	신계약마스터 AS A
	INNER JOIN	사원_사용인코드 AS B(nolock) ON		A.보험사코드 = B.보험사코드 AND	A.모집인사용인코드 = B.사용인코드
	WHERE   A.작업일자 = @작업일자  
	AND		A.보험사코드   =   @보험사코드 
	AND		A.접수상태     =   @접수상태 

	-- 2. 납입방법 Update
	UPDATE	A
	   SET	납입방법 = C.계약상태
	  FROM	신계약마스터 AS A
	INNER JOIN
			계약_계약상태값관리 AS C(nolock)
	ON		A.보험사코드 = C.보험사코드
	AND		A.납입방법 = C.원수사계약상태
	AND		C.구분 = '납방'
	WHERE	A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드 
	AND		A.접수상태 = @접수상태

	-- 3. 보종 Update
	UPDATE	A
	SET		보종코드 = ISNULL(P2.보종코드, '없음')--, 계약구분 = P2.계약구분
	FROM	신계약마스터 AS A
	LEFT OUTER JOIN
			상품보종마스터v AS P2 ON		A.보험사코드 = P2.보험사코드
	AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	WHERE   A.작업일자 = @작업일자
	AND		A.보험사코드 = @보험사코드 
	AND		A.접수상태 = @접수상태
	AND     ISNULL(P2.보종코드, '') NOT IN ('없음', '')
	
	
	-- 상품코드 
	select @상품코드 =  convert(numeric,Max(상품코드))+1 from 상품보종마스터 
	 
	-- 2020.06.09 손혜진 주석처리 : 백지수 과장요청 - 수기로 확인해서 직접 등록함
	-- 3-1. 보종코드 없는 경우 상품 및 코드 등록
	--INSERT INTO 상품보종마스터(보험사코드,상품명,상품코드,  보종코드,등록구분,  등록사원코드, 등록일자, 수정사원코드, 수정일자)
	--SELECT	A.보험사코드, A.상품명 
	--        , convert(nvarchar(30),@상품코드 + ROW_NUMBER() OVER( ORDER BY A.보험사코드,A.상품명 DESC)) 상품코드
	--		, '','신계약업로드',  @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
	--FROM	신계약마스터 AS A(nolock)
	----LEFT OUTER JOIN
	----		상품보종마스터 AS P2(nolock) ON		A.보험사코드 = P2.보험사코드
	----        AND		REPLACE(REPLACE(RTRIM(LTRIM(P2.상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	--WHERE	--ISNULL(P2.보종코드, '') IN ('없음', '')
	-- 		ISNULL(A.상품명, '') <> ''
	--and     A.작업일자 = @작업일자
	--AND		A.보험사코드 = @보험사코드 
	--AND		A.접수상태 = @접수상태 
	--and not exists( select 'x' from 상품보종마스터 b(nolock) where 보험사코드 = A.보험사코드 
	--                       and REPLACE(REPLACE(RTRIM(LTRIM(상품명)), ' ', ''), ',', '') = REPLACE(REPLACE(RTRIM(LTRIM(A.상품명)), ' ', ''), ',', '')
	--			  )
	-- GROUP BY A.보험사코드, A.상품명

	 -- 4-1. 계약상태... 
    UPDATE	A
	 SET	  계약상태		= b.계약상태  
	FROM	신계약마스터 AS A
	  inner join 계약_계약상태값관리 b(nolock) on b.보험사코드 = a.보험사코드 and a.계약상태_원수사 = b.원수사계약상태 and b.구분 = '계약'
	WHERE	A.작업일자   = @작업일자
	AND		A.보험사코드 = @보험사코드 
	AND		A.접수상태   = @접수상태 


	-- 4-2. 계약상세상태
	UPDATE	A 
	  SET
			계약상세상태	= b.계약상세  
	FROM	신계약마스터 AS A
	  inner join 계약_계약상태값관리 b(nolock) on b.보험사코드 = a.보험사코드 and b.계약상태 = a.계약상태 and a.계약상태_원수사 = b.원수사계약상태 and b.구분 = '계약'
	WHERE	A.작업일자   = @작업일자
	AND		A.보험사코드 = @보험사코드 
	AND		A.접수상태   = @접수상태 
	 
	 
   -- select 계약상태_원수사, 계약상태, 계약상세상태,* from 신계약마스터 where 증권번호 ='23481679'
   -- select 계약일자, 최종납입월도, 최종납입회차, 최종납입일 from 계약마스터 where 증권번호 ='23481679'

	-- select * from 신계약마스터 where 보험사코드='ISR110'

	/*
	UPDATE	A
	SET		계약상태		= (CASE WHEN ISNULL(A.계약상태_원수사, '') <> '' THEN ISNULL(B.계약상태, '') ELSE ISNULL(B.계약상태, 'C01') END)
			,계약상세상태	= (CASE WHEN ISNULL(B.계약상세, '') <> '' THEN B.계약상세 ELSE '001' END)
	FROM	계약_장기신계약업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.계약상태_원수사 = B.원수사계약상태
	AND		B.구분 = '계약'
	INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS139' AND B.계약상태 = C.CD_CODE AND C.YN_USE = 'T'
	WHERE	A.계약일자 LIKE @작업일자 + '%'
	AND		A.보험사코드 = @보험사코드
	AND		A.수정사원코드 = @등록사원코드	
	*/

	-- 5. 계약 업로드 데이터 수집
    SELECT	A.보험사코드
			,증권번호
			,계약일자
			,A.보종코드
			,납입방법
			,CONVERT(VARCHAR(100), 상품명) AS 상품명
			,보험사상품코드 
			,보험가입금액 
			,원보험료
			,실납입보험료
			,CONVERT(NUMERIC(18, 0), 0) AS 월납P
			,ISNULL(월납환산P, 0) AS 월납환산P
			,CONVERT(NUMERIC(18, 0), 0) AS 보험사환산P_1차년도
			,ISNULL(환산P_1차년도, 0) AS 환산P_1차년도 -- ,CONVERT(NUMERIC(18, 0), 0) AS 환산P_1차년도 -- 2021-10-07 금액반영되도록 변경, 김대영과장
			,ISNULL(환산P_2차년도, 0) AS 환산P_2차년도 -- ,CONVERT(NUMERIC(18, 0), 0) AS 환산P_1차년도 -- 2021-10-07 금액반영되도록 변경, 김대영과장
			,ISNULL(환산P_3차년도, 0) AS 환산P_3차년도 -- ,CONVERT(NUMERIC(18, 0), 0) AS 환산P_1차년도 -- 2021-10-07 금액반영되도록 변경, 김대영과장
			,CONVERT(NUMERIC(18, 0), 0) AS MC_1차년도
			--,ISNULL(B.조정율, 1) AS 조정율
			,CONVERT(NUMERIC(18, 0), 0) AS 조정율
			,CONVERT(VARCHAR(20), 모집인사용인코드) AS 모집인사용인코드
			,CONVERT(VARCHAR(10), 모집인사원코드) AS 모집인사원코드
			,CONVERT(VARCHAR(80), 계약자명) AS 계약자명
			,REPLACE(계약자주민번호, '-', '') AS 계약자주민번호
			,계약자연락처
			,계약자주소
			,계약자상세주소
			,CONVERT(VARCHAR(80), 주피보험자) AS 주피보험자
			,REPLACE(주피보험자주민번호, '-', '') AS 주피보험자주민번호
			,주피보험자연락처
			,주피보험자주소
			,주피보험자상세주소
			,자동이체은행명
			,자동이체계좌번호
			,자동이체예금주
			,이체일
			,접수상태
			,ISNULL(계약상태_원수사, '') AS 계약상태_원수사
			,ISNULL(계약상태, 'C01') AS 계약상태
			,ISNULL(계약상세상태, '01') AS 계약상세상태
			,납입기간
			,DBO.UFN_GET_NMCODE('IS182', 납입기간종류) AS 납입기간종류
			,보험기간
			,DBO.UFN_GET_NMCODE('IS182', 보험기간종류) AS 보험기간종류
			,모바일계약여부, A.소멸일자 
			,A.수금방법
			,A.최종회차
			,A.최종월도
			,case when isdate(A.최종납입일) = 0 then A.계약일자 else A.최종납입일 end as 최종납입일 

	INTO	#신계약마스터    -- drop table #신계약마스터
	FROM	신계약마스터 AS A(nolock) --where 증권번호 ='25774295'
	--LEFT OUTER JOIN
	--		FAV5_ISRBOJONG_KRATE AS B
	--ON		A.보험사코드 = B.보험사코드
	--AND		ISNULL(A.보종코드, '생보') = B.보종코드 -- 상품명으로 보종 매칭 시 보종이 없는 경우는 '보종'으로 강제 매칭하여 조정율 계산
	--AND		LEFT(A.계약일자, 6) BETWEEN 적용년월시작 AND 적용년월종료
	WHERE   A.작업일자   = @작업일자
	AND		A.보험사코드 =  @보험사코드 
	AND		A.접수상태   = @접수상태

	CREATE NONCLUSTERED INDEX idx_01 ON #신계약마스터(증권번호, 보험사코드);
	  
	
	-- 6. 월납P 계산
	UPDATE	A
	SET		월납P	= (CASE	납입방법	WHEN '월납'		THEN 원보험료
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

	-- 7. 보험사 조정율에 따른 계산 UPDATE
	/*UPDATE	A
	SET		보험사환산P_1차년도	= 월납환산P
			,환산P_1차년도		= (월납환산P * 조정율)
			,MC_1차년도			= (월납환산P * 조정율)
	FROM	#신계약마스터 AS A
	*/
	-- 8. 보험료, 성적 계산한 데이터로 신계약 테이블에 UPDATE
	UPDATE	A
	SET		원보험료				= ISNULL(B.원보험료, 0)
			,실납입보험료			= ISNULL(B.실납입보험료, 0)
			,월납P					= ISNULL(B.월납P, 0)
			,보험사환산P_1차년도	= ISNULL(B.월납환산P, 0)
			--,MC_1차년도				= ISNULL(B.MC_1차년도, 0)
			--,환산P_1차년도			= ISNULL(B.환산P_1차년도, 0)
	FROM	신계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	where A.작업일자 = @작업일자
	  and A.보험사코드 = @보험사코드 
	  and A.접수상태 = @접수상태
	 

    -- 2020-11-10 추가, 정산분은 계약마스터에 반영 안함
    if @접수상태 = '정산'
    begin
        goto end_of_sp
    end


	-- 9. 기존 계약이 존재할 때 처리 부분 시작
	-- 9-1. 보험료, 성적 및 계약상태 UPDATE 처리
	UPDATE	A
	SET		--조정율					= B.조정율
			-- 보험가입금액			= ISNULL(B.보험가입금액, 0)
			--,원보험료				= ISNULL(B.원보험료, 0)
			--,실보험료				= ISNULL(B.실납입보험료, 0)
			--,월납P					= ISNULL(B.월납P, 0)
			--,월납환산P				= ISNULL(B.월납환산P, 0)
			--,보험사환산P_1차년도	= ISNULL(B.보험사환산P_1차년도, 0) 

            환산P_1차년도	= ISNULL(B.환산P_1차년도, 0) --2021-10-07 추가, 환산보험료 반영되도록, 김대영과장 요청

			,계약상태               = B.계약상태
			,계약상세상태           = B.계약상세상태 
			,계약상태_원수사        = B.계약상태_원수사
			,상태변경일자 = case when A.계약상태 <> B.계약상태 then @현재일자 else A.상태변경일자  end
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	--AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)

	-- 9-2. 모집사원코드 UPDATE 처리 (기존 Data에 사용인코드가 존재하면서, 사원코드 값이 없는 경우만..)
	/*UPDATE	A
	SET		모집사원코드 = C.사원코드
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	    ON		A.보험사코드 = B.보험사코드
	    AND		A.증권번호 = B.증권번호
	INNER JOIN
			사원_사용인코드 AS C(nolock)
	    ON		A.보험사코드 = C.보험사코드
	    AND		A.모집사용인코드 = C.사용인코드
	WHERE	ISNULL(A.모집사용인코드, '') <> ''
	  AND		ISNULL(A.모집사원코드, '') = ''
	  --AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)
*/
	update A set 
	  모집사원코드 = C.사원코드 , 모집사용인코드 = B.모집인사용인코드 
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	    ON		A.보험사코드 = B.보험사코드
	    AND		A.증권번호 = B.증권번호
	INNER JOIN 사원_사용인코드 AS C(nolock)  ON		A.보험사코드 = C.보험사코드   AND	B.모집인사용인코드 = C.사용인코드
	WHERE  ((    ISNULL(A.모집사용인코드, '') = '' or ISNULL(A.모집사원코드, '') = '')
	  or   (    ISNULL(A.모집사용인코드, '') <> '' AND		ISNULL(A.모집사원코드, '') = '')
	  )

	-- 9-3. 수금사원코드 UPDATE 처리 (기존 Data에 사용인코드가 존재하면서, 사원코드 값이 없는 경우만..)
	UPDATE	A
	SET		수금사원코드 = C.사원코드, 수금사용인코드 = B.모집인사용인코드 
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	INNER JOIN	사원_사용인코드 AS C(nolock) ON		A.보험사코드 = C.보험사코드	AND		B.모집인사용인코드 = C.사용인코드
	WHERE  ((    ISNULL(A.수금사용인코드, '') = '' or ISNULL(A.수금사원코드, '') = '')
	  or   (    ISNULL(A.수금사용인코드, '') <> '' AND		ISNULL(A.수금사원코드, '') = '')
	  )
	/*WHERE	ISNULL(A.수금사용인코드, '') <> ''
	AND		ISNULL(A.수금사원코드, '') = ''*/
	--AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)

	-- 9-4. 기타 정보 UPDATE 처리 (업로드할 항목에 값이 없으면 UPDATE 하지 않음)
	UPDATE	A
	SET		--계약일자			= (CASE WHEN ISNULL(B.계약일자, '') = '' THEN A.계약일자 ELSE B.계약일자 END)
			
            -- 2020-11-09, 벡지수과장, 신계약 신규등록시만 계약자명 적용
             -- 계약자명			= (CASE WHEN ISNULL(B.계약자명, '') = '' THEN A.계약자명 ELSE B.계약자명 END)
            
            계약자주소1		= (CASE WHEN ISNULL(B.계약자주소, '') = '' THEN A.계약자주소1 ELSE B.계약자주소 END)
			,계약자주소2		= (CASE WHEN ISNULL(B.계약자상세주소, '') = '' THEN A.계약자주소2 ELSE B.계약자상세주소 END)
			,주피보험자명		= (CASE WHEN ISNULL(B.주피보험자, '') = '' THEN A.주피보험자명 ELSE B.주피보험자 END)
			,주피보험자주소		= (CASE WHEN ISNULL(B.주피보험자주소, '') = '' THEN A.주피보험자주소 ELSE B.주피보험자주소 END)
			,주피보험자상세주소	= (CASE WHEN ISNULL(B.주피보험자상세주소, '') = '' THEN A.주피보험자상세주소 ELSE B.주피보험자상세주소 END)
			,상품명				= (CASE WHEN ISNULL(B.상품명, '') = '' THEN A.상품명 ELSE B.상품명 END)
			,보종코드			= (CASE WHEN ISNULL(B.보종코드, '') = '' THEN A.보종코드 ELSE B.보종코드 END)
			,납입주기			= (CASE WHEN ISNULL(B.납입방법, '') = '' THEN A.납입주기 ELSE B.납입방법 END)
			,이체일자			= (CASE WHEN ISNULL(B.이체일, '') = '' THEN A.이체일자 ELSE B.이체일 END)
			,납기코드			= (CASE WHEN ISNULL(B.납입기간, '') = '' THEN A.납기코드 ELSE B.납입기간 END)
			,납입기간종류		= (CASE WHEN ISNULL(B.납입기간종류, '') = '' THEN A.납입기간종류 ELSE B.납입기간종류 END)
			,보험기간			= (CASE WHEN ISNULL(B.보험기간, '') = '' THEN A.보험기간 ELSE B.보험기간 END)
			,보험기간종류		= (CASE WHEN ISNULL(B.보험기간종류, '') = '' THEN A.보험기간종류 ELSE B.보험기간종류 END)	
			,소멸일자           = B.소멸일자 	
			,보험사상품코드		= (CASE WHEN ISNULL(B.보험사상품코드, '') = '' THEN A.보험사상품코드 ELSE B.보험사상품코드 END)	
			,최종납입일         = B.최종납입일 	
			,수정사원코드		= @등록사원코드
			,수정일자			= GETDATE()
	FROM	계약마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	--AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)

	-- 10. 기존 계약이 없는 경우 INSERT
	INSERT INTO 계약마스터(보험사코드, 증권번호, 계약일자, 보험개시일자, 계약구분, 보종코드, 상품명,보험사상품코드
			,납입주기, 보험가입금액, 초회보험료, 원보험료, 실보험료, 월납P, 월납환산P
			,보험사환산P_1차년도--, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			--,MC_1차년도, MC_2차년도, MC_3차년도
			,모집사용인코드, 모집사원코드, 수금사용인코드, 수금사원코드, 관리인사용인코드, 관리사원코드
			,계약자구분, 계약자명, 계약자주민번호, 계약자휴대폰번호, 계약자휴대폰번호2, 계약자휴대폰번호3, 계약자주소1, 계약자주소2
			,주피보험자구분, 주피보험자명, 주피보험자주민번호, 주피보험자휴대폰번호, 주피보험자휴대폰번호2, 주피보험자휴대폰번호3, 주피보험자주소, 주피보험자상세주소
			,은행명, 계좌번호, 예금주, 이체일자, 접수상태,  조정율
			,계약상태_원수사, 계약상태, 계약상세상태, 계약상태_지사
			,납기코드, 납입기간종류, 보험기간, 보험기간종류, 소멸일자
			,수금방법, 최종납입회차,최종납입월도,최종납입일
			,등록사원코드, 등록일자, 수정사원코드, 수정일자
			,원수사수금사용인코드, 원수사수금사원코드 --, 상태변경일자
			)
	SELECT	보험사코드
			,증권번호
			,계약일자
			,계약일자 AS 보험개시일자
			/*,(CASE WHEN 보종코드 = '일반' THEN '일반' 
			       WHEN 보종코드 IN ('자차','자동차') THEN '자동차' 
				   ELSE '장기' END)*/
		    ,b.STR_RELATION1 AS 계약구분
			,보종코드
			,상품명
			,보험사상품코드
			,납입방법
			,보험가입금액
			,원보험료 AS 초회보험료
			,원보험료
			,실납입보험료 AS 실보험료
			,월납P
			,월납환산P
			,보험사환산P_1차년도 AS 보험사환산P_1차년도 
			,환산P_1차년도 AS 환산P_1차년도 
			,환산P_2차년도 AS 환산P_2차년도 
			,환산P_3차년도 AS 환산P_3차년도 
			,모집인사용인코드 AS 모집사용인코드
			,모집인사원코드 AS 모집사원코드
			,모집인사용인코드 AS 수금사용인코드
			,모집인사원코드 AS 수금사원코드
			,모집인사용인코드 AS 관리사용인코드
			,모집인사원코드 AS 관리사원코드
			,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 계약자구분
			,계약자명
			,계약자주민번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 0) ELSE '' END) AS 계약자휴대폰번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 1) ELSE '' END) AS 계약자휴대폰번호2
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 2) ELSE '' END) AS 계약자휴대폰번호3
			,계약자주소
			,계약자상세주소
			,(CASE WHEN LEN(주피보험자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 주피보험자구분
			,주피보험자 AS 주피보험자명
			,주피보험자주민번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 0) ELSE '' END) AS 주피보험자휴대폰번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 1) ELSE '' END) AS 주피보험자휴대폰번호2
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 2) ELSE '' END) AS 주피보험자휴대폰번호3
			,주피보험자주소
			,주피보험자상세주소
			,자동이체은행명
			,자동이체계좌번호
			,자동이체예금주
			,이체일
			,'접수' AS 접수상태
			--,'신계약업로드' AS 비고 
			,조정율
			,계약상태_원수사
			,계약상태
			,계약상세상태
			,계약상태 AS 계약상태_지사
			,납입기간
			,납입기간종류
			,보험기간
			,보험기간종류
			,소멸일자
			,수금방법
			,최종회차
			,최종월도
			,최종납입일 
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
			,모집인사용인코드 AS 원수사수금사용인코드
			,모집인사원코드 AS 원수사수금사원코드
			--,case when A.계약상태 ='C01' then A.계약일자 else @현재일자 end
	FROM	#신계약마스터 AS A
	        left outer join SY_HRCODE b(nolock) on A.보종코드 = b.CD_CODE and b.CL_CODE = 'IS22'
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약마스터(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
						)

	-- 11. 계약마스터_피보험자
	-- 11-1. 계약마스터_피보험자 계약자 DATA 삭제
	/*DELETE	A
	FROM	계약마스터_피보험자 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.고객구분 = '1'
	AND		ISNULL(B.계약자명, '') = ''
	*/
	-- 11-2. 계약마스터_피보험자 계약자 DATA INSERT
	/*INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3, 메모
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'1' AS 고객구분
			,(CASE WHEN LEN(계약자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,계약자명 AS 피보험자명
			,계약자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 0) ELSE '' END) AS 피보험자휴대폰번호
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 1) ELSE '' END) AS 피보험자휴대폰번호2
			,(CASE WHEN ISNULL(계약자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](계약자연락처, '-', 2) ELSE '' END) AS 피보험자휴대폰번호3
			,'' AS 메모
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터
	WHERE	ISNULL(계약자명, '') <> ''

	-- 11-3. 계약마스터_피보험자 피보험자 DATA 삭제
	DELETE	A
	FROM	계약마스터_피보험자 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.고객구분 = '2'
	AND		ISNULL(B.주피보험자, '') = ''

	-- 11-4. 계약마스터_피보험자 피보험자 DATA INSERT
	INSERT INTO 계약마스터_피보험자(보험사코드, 증권번호, 고객구분, 피보험자구분, 피보험자명, 피보험자주민번호, 외국인구분
			,피보험자휴대폰번호, 피보험자휴대폰번호2, 피보험자휴대폰번호3, 메모
			,등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,'2' AS 고객구분
			,(CASE WHEN LEN(주피보험자주민번호) IN (8, 9, 10) THEN '2' ELSE '1' END) AS 피보험자구분
			,주피보험자 AS 피보험자명
			,주피보험자주민번호 AS 피보험자주민번호
			,'N' AS 외국인구분
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 0) ELSE '' END) AS 피보험자휴대폰번호
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 1) ELSE '' END) AS 피보험자휴대폰번호2
			,(CASE WHEN ISNULL(주피보험자연락처, '') <> '' THEN dbo.[FN_SPLIT_VAL](주피보험자연락처, '-', 2) ELSE '' END) AS 피보험자휴대폰번호3
			,'' AS 메모
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터
	WHERE	ISNULL(주피보험자, '') <> ''

	*/

	-- 12. 계약상태이력
	-- 12-1. 1회차 "정상" 이력 데이터 존재 시 (성적 부분만) UPDATE
	/*UPDATE	A
	SET		--납입보험료 = B.원보험료
			--,실납입보험료 = B.실납입보험료
			--,보험사환산P_1차년도 = B.보험사환산P_1차년도 
			,계약상태_원수사 = B.계약상태_원수사
			,수정사원코드 = @등록사원코드
			,수정일자 = GETDATE()
	FROM	계약상태이력 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	--AND		A.회차 = 1
	AND		A.계약상태 = B.계약상태    --1회차 정상 건만
	--AND		A.계약상세상태 = '01'
	--AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)
	*/
	-- 12-2. 1회차 "정상" 이력 데이터가 없는 경우 INSERT
	INSERT INTO 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 회차
			,계약상태, 계약상세상태, 납입보험료, 실납입보험료
			,보험사환산P_1차년도, 보험사환산P_2차년도, 보험사환산P_3차년도
			,환산P_1차년도, 환산P_2차년도, 환산P_3차년도
			,MC_1차년도, MC_2차년도, MC_3차년도, 계약상태_원수사
			, 등록사원코드, 등록일자, 수정사원코드, 수정일자)
	SELECT	보험사코드
			,증권번호
			,case when 계약상태='C01' then 계약일자 else @현재일자 end AS 시작일자 
			,'99991231' AS 종료일자
			,1 AS 회차
			,A.계약상태
			,A.계약상세상태
			,원보험료 AS 납입보험료
			,실납입보험료
			,보험사환산P_1차년도 AS 보험사환산P_1차년도
			,보험사환산P_1차년도 AS 보험사환산P_2차년도
			,보험사환산P_1차년도 AS 보험사환산P_3차년도
			,환산P_1차년도 AS 환산P_1차년도
			,환산P_2차년도 AS 환산P_2차년도
			,환산P_3차년도 AS 환산P_3차년도
			,MC_1차년도 AS MC_1차년도
			,MC_1차년도 AS MC_2차년도
			,MC_1차년도 AS MC_3차년도
			,계약상태_원수사
			--,'신계약업로드' AS 비고
			,@등록사원코드 AS 등록사원코드
			,GETDATE() AS 등록일자
			,@등록사원코드 AS 수정사원코드
			,GETDATE() AS 수정일자
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약상태이력(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							--AND		회차 = 1
							AND		계약상태 =  A.계약상태     --1회차 정상 건만
	                        --AND		isnull(계약상세상태,'') =  '001'
						)
     --and A.계약상태 ='C01'  -- 정상건만 우선 반영...

						
/*
	/*************************************************************************************
		                     보유계약 [계약상태이력] 작업 (시작)    ==> 정상이 아닌건...처리...     
    --생보만 반영
	**************************************************************************************/
    --IF (LEFT(@보험사코드,4) = 'ISR1')   --생보이면
	--BEGIN
	     -- 1.이미존재하는 계약의 계약상태 변경   
         SELECT A.* 
	            ,LEFT(@작업일자,6)+'01'  AS 시작일자  --기본값
	     	   ,'99991231'        AS 종료일자
	     	   ,ISNULL(B.계약상태,'')     AS 마스터_계약상태
	     	   ,ISNULL(B.계약상세상태,'') AS 마스터_계약상세상태 
			   ,ISNULL(B.최종납입월도,'') AS 마스터_최종납입월도
			   ,B.최종납입회차 as 납입회차 , case when isnull(B.최종납입일,'') = '' then A.계약일자 else B.최종납입일 end as 최종납입일자 
           INTO #tmp_계약상태이력  -- drop table #tmp_계약상태이력
           FROM #신계약마스터 A
	            INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
           WHERE A.계약상태 <> ''
		     AND (A.계약상태 <> isnull(B.계약상태,''))
             --AND (A.계약상태 <> B.계약상태 OR A.계약상세상태 <> B.계약상세상태)   
             -- 계약상태, 계약상세..값에 따른 반영안되게 처리
             AND NOT (A.계약상태 = 'C01'
                       AND A.계약상태_원수사 IN ('기타만기','납입면제','납입완료','만기','만기경과','만기미환급','만기소멸','사고','사고소멸','사망감소','사망종료','이재소멸','전손')
                      )
                    --and not (b.계약상태 = '휴면' and b.계약상세상태 in ('휴면','휴면해지'))
	         AND ISNULL(A.보종코드,'') NOT IN ('일반','자차','자동차')

		 --계약마스터의 계약상태값(C02:청약철회) = 새로운 수금자료의 계약상태값(C04:반송)인 경우에는 계약상태값 변경하지 않는다.
		 ------------------------------------------------------------------------------------------//시작
		 --계약마스터의 계약상태값(C02:청약철회) = 새로운 수금자료의 계약상태값(C04:반송)인 경우 삭제
		 DELETE FROM #tmp_계약상태이력 WHERE 계약상태 = 'C02' AND 마스터_계약상태 = 'C04';
		 --계약마스터의 계약상태값(C04:반송) = 새로운 수금자료의 계약상태값(C02:청약철회)인 경우 삭제
		 DELETE FROM #tmp_계약상태이력 WHERE 계약상태 = 'C04' AND 마스터_계약상태 = 'C02';

		 --계약마스터의 계약상태값(C02:청약철회) = 새로운 수금자료의 계약상태값(C12:마감후청약철회)인 경우 삭제
		 DELETE FROM #tmp_계약상태이력 WHERE 계약상태 = 'C02' AND 마스터_계약상태 = 'C12';
		 --계약마스터의 계약상태값(C12:마감후청약철회) = 새로운 수금자료의 계약상태값(C02:청약철회)인 경우 삭제
		 DELETE FROM #tmp_계약상태이력 WHERE 계약상태 = 'C12' AND 마스터_계약상태 = 'C02';
		 ------------------------------------------------------------------------------------------//끝


		    DECLARE  
			 @증권번호     VARCHAR(50)  = ''
            ,@시작일자     VARCHAR(8)   = ''
            ,@종료일자     VARCHAR(8)   = ''
			,@회차         INT          = 1
            ,@계약상태     VARCHAR(20)  = ''
            ,@계약상세상태 VARCHAR(20)  = ''
			,@계약상태_원수사 varchar(50) = ''
			,@현재일자        VARCHAR(8)   = ''
			,@업적년월말일자  VARCHAR(8)   = ''
			,@작업일자2       varchar(8)    = ''
			 
		   SET @작업일자2	= LEFT(@작업일자,6) + RIGHT(CONVERT(VARCHAR(8), GETDATE(), 112),2)  --작업년월+현재일자
		   --현재일자 설정
		   SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);   
		   --업적년월말일자 설정
		   SELECT @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(D,-1,DATEADD(M,1,LEFT(@작업일자2,6)+'01')),112);

         IF EXISTS(SELECT 'X' FROM #tmp_계약상태이력 WHERE 계약상태 <> '') 
	     BEGIN
		       --납입회차 없을 경우 계약마스터 (납입회차) 반영
			   ------------------------------------------------------------//시작			   
		      /* UPDATE A
		  	      SET A.납입회차 = B.최종납입회차	, 최종납입일자 = case when isnull(b.최종납입일,'')='' then A.계약일자 else b.최종납입일 end 	     
		  	     FROM #tmp_계약상태이력 A
				      INNER JOIN 계약마스터 B (NOLOCK) ON A.증권번호 = B.증권번호 AND A.보험사코드 = B.보험사코드 
		  	   -- WHERE ISNULL(A.납입회차,0) = 0
			   */
			   ------------------------------------------------------------//끝

		       /*********************************************************
                   계약상태변경 테이블에 시작일자 조정작업 (시작)
               **********************************************************/
			   --공통사항
			   ------------------------------------------------------------//시작
			   --부활자료(계약상태 = 정상, 이전계약상태 = 실효)
		      /* UPDATE A
		  	      SET A.시작일자 = (CASE WHEN ISNULL(A.최종납입일자, '') = '' THEN LEFT(@작업일자, 6) + '25' ELSE A.최종납입일자 END) -- 최종납입일이 없으면, 업적년월 + 25일
				     ,A.계약상세상태 = '004'  --부활
		  	     FROM #tmp_계약상태이력 A
		  	    WHERE A.계약상태 = 'C01'
				  AND A.마스터_계약상태 = 'C07'  --실효
			   ------------------------------------------------------------//끝
			   */
               IF (LEFT(@보험사코드,4) = 'ISR1')   --생보이면
	           BEGIN
		           --1.[정상건이 아닌 경우] 시작일자 설정
		            UPDATE A
		  	         SET A.시작일자 = (CASE WHEN ISNULL(A.소멸일자,'') NOT IN ('','00000000') AND ISDATE(A.소멸일자) = 1 THEN A.소멸일자 
		  	    	                        ELSE (CASE WHEN ISDATE(A.마스터_최종납입월도+'01') = 1
                                                       THEN CONVERT(VARCHAR(6),DATEADD(MM,3,A.마스터_최종납입월도+'01'),112)+'01'
		  	                                           ELSE A.시작일자 
		  	                                           END) 
                                              END)
		  	        FROM #tmp_계약상태이력 A
		  	       WHERE A.계약상태 <> 'C01'

				    /*
				    --부활자료(계약상태 =정상, 이전계약상태 = 정상이 아닐때, 최종납입월도 - 이전납입월도 >= 2)
		            UPDATE A
		  	           SET A.시작일자 = @업적년월+'01'
					      ,A.계약상세상태 = '004'  --부활
		  	         FROM #tmp_계약상태이력 A
		  	        WHERE A.계약상태 = 'C01'
				      AND A.마스터_계약상태 = 'C08'
				      AND ISDATE(A.최종납입월도+'01') = 1
				      AND ISDATE(A.마스터_최종납입월도+'01') = 1
				      AND DATEDIFF(MM,A.마스터_최종납입월도+'01',A.최종납입월도+'01') >= 2
                    */

			        --2.[정상건이 아닌 경우] 시작일자 < 업적년월+'01' 과거 일자로 생성된 경우 업적년월+'01' 설정
		            UPDATE A
		  	           SET A.시작일자 = (CASE WHEN (LEFT(@현재일자,6) = LEFT(@작업일자,6)) THEN @현재일자 --당월 작업시 현재일자 설정
					                          ELSE @업적년월말일자      --업적년월말일자 설정
											  END)	   --LEFT(@작업일자,6)+'01'
		  	          FROM #tmp_계약상태이력 A
		  	         WHERE A.계약상태 <> 'C01'
				       AND A.시작일자 < LEFT( @작업일자,6)+'01'
		       END
		       /*********************************************************
                   계약상태변경 테이블에 시작일자 조정작업 (끝)
               **********************************************************/
                  		    	
		       -- fetch 돌면서, 계약상태이력 생성
		       ------------------------------------------------------//시작
               DECLARE AA CURSOR FOR 
		          
		       SELECT 증권번호,납입회차,시작일자,종료일자,계약상태,계약상세상태 ,계약상태_원수사
			     FROM #tmp_계약상태이력  
				WHERE 계약상태 <> ''
				ORDER BY 증권번호,납입회차
		              
		       OPEN AA;
	                   		  
		       FETCH AA INTO  @증권번호,@회차,@시작일자,@종료일자,@계약상태,@계약상세상태,@계약상태_원수사;
	                   
		       WHILE @@FETCH_STATUS <> -1
		       BEGIN
                     --계약상태변경이력 저장
		             EXEC P_타생손보_계약상태변경 @보험사코드,@증권번호,@회차,@시작일자,@종료일자,@계약상태,@계약상세상태,@계약상태_원수사,'신계약반영',@등록사원코드
		                  
		              FETCH AA INTO @증권번호,@회차,@시작일자,@종료일자,@계약상태,@계약상세상태,@계약상태_원수사;   
		       END
	                   
		       CLOSE AA;
		       DEALLOCATE AA;
		       ------------------------------------------------------//끝
         END
	--END
	/*************************************************************************************
		                     보유계약 [계약상태이력] 작업 (끝)        
	**************************************************************************************/
	*/

	 

	-- 13-3. 수금마스터 1회 납입 데이터가 있는 경우 UPDATE
/*	UPDATE	A
	SET		보험료			= B.원보험료
			,입금보험료		= B.실납입보험료
			,최종월도		= LEFT(B.계약일자, 6)
			,최종입금일		= B.계약일자
			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약_수금마스터 AS A
	INNER JOIN
			#신계약마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입회차 = 1
	--AND     A.마감아이디 = 0   --마감안된 신계약만 적용(※2019.07.28 백성흠)
*/
	-- 13-4. 수금마스터 1회 납입 데이터가 없는 경우 INSERT
	INSERT INTO 계약_수금마스터(수금반영일자, 보험사코드, 증권번호, 납입회차,  보험료, 입금보험료, 최종월도, 최종입금일
			,등록사원코드, 수정사원코드)
	SELECT	 계약일자 
			,보험사코드
			,증권번호
			,1 AS 납입회차
			--,'' AS 수금반영일자c
			,원보험료 AS 보험료
			,실납입보험료 AS 입금보험료
			,LEFT(계약일자, 6) AS 최종월도
			,계약일자 AS 최종입금일
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	FROM	#신계약마스터 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = 1
						)
 
	-- 15. 업로드 사항 UPDATE
	UPDATE	A
	SET		계약반영여부 = 'Y'
	FROM	신계약마스터_업로드 AS A
	    inner join 계약마스터 b(nolock) on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
	WHERE	A.작업일자     = @작업일자
	AND		A.보험사코드   = @보험사코드 
	AND		A.접수상태     = @접수상태

	-- 과거계약건 삭제
	delete a 
	   from 신계약마스터 a
	   inner join 신계약마스터_업로드 b(nolock) on a.작업일자 = b.작업일자 and a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.접수상태 = b.접수상태 and b.신계약여부 ='N' 
	  where a.작업일자   = @작업일자 
	    and a.보험사코드 = @보험사코드 
		and a.접수상태   = @접수상태 
	

    -- 2020-11-10 추가
    end_of_sp: -- 정산분인 경우 사용


	-- 2.대량작업로그생성작업 ==> 종료시..
	exec P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호,'신계약', @tmp_일련번호 output  
	  

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
