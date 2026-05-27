-- =============================================
-- Author:		 
-- Create date: 2016.03.16
-- Description:	수금 최종 반영

/*
SELECT * FROM 계약_수금마스터 WHERE 업적년월 = '201604' AND 계약반영여부 = 'Y' ORDER BY 증권번호

SELECT	A.계약반영여부, A.계약미반영사유, B.*
FROM	계약_수금마스터 a
		INNER JOIN 계약마스터v b ON A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
WHERE	업적년월 = '201604'
ORDER BY A.증권번호
*/
-- EXEC P_ContractUpload_수금_02_반영  5756, '20200420', 'ISR103', 'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금_02_반영](
      @수금번호         int = 0
	, @수금반영일자		VARCHAR(8)	= ''
	, @보험사코드	VARCHAR(15) = ''
	, @등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		 @i		INT
		,@월차	INT
		,@현재일자 VARCHAR(8) = ''
		,@MSG  varchar(100)

    SELECT @현재일자 = CONVERT(VARCHAR(8),GETDATE(),112);

	
	if isnull(@수금번호,0) = 0 begin

	        SET @MSG = ' 수금번호가 생성되지 않았습니다.[오류발생].';

			RAISERROR(@MSG,16,-1)
			RETURN
	end
	
   -- 1. 대량작업로그생성작업 ==> 시작시...
	declare   @A_프로시져명 varchar(200) = object_name(@@procid)
	        , @Rtn_일련번호 bigint   -- 시작시 생성 일련번호
	        , @tmp_일련번호 bigint   -- 종료시,,, 임시.
			, @A_작업사원 varchar(10) = @등록사원코드
			, @A_작업명   varchar(200) = '수금업로드 최종반영 ==> 수금반영일자='+@수금반영일자+' 보험사='+@보험사코드+' 수금번호='+convert(varchar(10),@수금번호) 

    exec P_SY_대량작업이력생성 'i', @A_프로시져명 , @A_작업명, @A_작업사원, 0,'수금반영', @Rtn_일련번호 output   
	 
 


	/***********************************************************************
		1.임시테이블 설정 (시작)
	***********************************************************************/
	CREATE TABLE #계약_수금업로드(
		 수금반영일자			VARCHAR(8)
		,보험사코드			VARCHAR(15)
		,증권번호			VARCHAR(50)
		,납입회차			BIGINT			DEFAULT 0
		,수금번호			int null
		,보험료				NUMERIC(18, 0)	DEFAULT 0
		,입금보험료			NUMERIC(18, 0)	DEFAULT 0
		,최종월도			VARCHAR(6)
		,최종입금일			VARCHAR(8)
		,납입방법			VARCHAR(50)
		,선수보험료			NUMERIC(18, 0)	DEFAULT 0
		,이전최종월도		VARCHAR(6)
		,월차				INT				DEFAULT 0
		,수금사용인         varchar(30)
		,수금사원코드       varchar(10)    null
		,실데이터			VARCHAR(1)		
		,계약반영여부		VARCHAR(2)		DEFAULT 'N'
		,계약미반영사유		VARCHAR(200)
		,누락계약여부       int      default 1
		,원본_납입회차	    BIGINT			DEFAULT 0
		,수금_계약일자	    VARCHAR(8) 
	)

	 
	/***********************************************************************
		1.임시테이블 설정 (끝)
	***********************************************************************/

	 

	-- 1) 수금 테이블 초기화
	DELETE	A
	  FROM 계약_수금마스터 AS A
	 WHERE 수금반영일자 = @수금반영일자
	   and 수금번호     = @수금번호 
	   AND 보험사코드   = @보험사코드
	   AND ISNULL(마감아이디,0) = 0    --마감전 자료만 삭제 가능

	-- 2) 대상 데이터 먼저 생성(중복은 제거하고, 일련번호 MAX 데이터만 가져옴)
	INSERT INTO #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 수금번호,  보험료, 입금보험료, 최종월도, 최종입금일, 납입방법,  월차, 실데이터, 원본_납입회차, 수금_계약일자,수금사용인  )
	SELECT	A.수금반영일자
			,A.보험사코드
			,A.증권번호
			,A.납입회차
			,A.수금번호 
			,ISNULL(A.보험료, 0) AS 보험료
			, case when ISNULL(A.입금보험료, 0) = 0 then ISNULL(A.보험료, 0)  else 입금보험료 end AS 입금보험료
			-- 선수보험료가 있는 경우 입금된 선수보험료 대비만큼 최종월도를 강제 변경함
			--,(CASE	WHEN ISNULL(A.선수보험료, 0) = 0
			--		THEN
			,			A.최종월도
			--		ELSE
			--			CONVERT(VARCHAR(6), DATEADD(MONTH, (A.선수보험료 / A.입금보험료), A.최종월도 + '01'), 112)
			--		END) AS 최종월도
			--,(CASE WHEN ISNULL(A.최종입금일, '') = '' THEN @현재일자 ELSE A.최종입금일 END) AS 최종입금일 -- 최종입금일이 없으면, 현재일자
			, A.최종입금일 
			,isnull((CASE WHEN ISNULL(K.계약상태, '') = '' THEN 납입방법 ELSE K.계약상태 END),'월납') AS 납입방법
			--,A.선수보험료
			,0   AS 월차
			,'Y' AS 실데이터
			,A.납입회차             AS 원본_납입회차
			,ISNULL(A.계약일자,'')  AS 수금_계약일자 
			,수금인사용인 
	FROM	계약_수금업로드 AS A(nolock)
	--left outer join 사원_사용인코드 sa(nolock) on A.수금인사용인 = sa.사용인코드 and sa.보험사코드 = @보험사코드 -- and sa.종료일자 ='99991231'
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K(nolock)
			ON		A.보험사코드 = K.보험사코드
			AND		A.납입방법 = K.원수사계약상태
			AND		K.구분 = '납방'
	WHERE	A.수금번호     = @수금번호 
	and     A.수금반영일자 = @수금반영일자
	AND		A.보험사코드   = @보험사코드
	--and     A.납입회차 <> 0 
	AND		A.일련번호 = (
							SELECT	MAX(일련번호)
							FROM	계약_수금업로드(nolock)
							WHERE	수금반영일자 = A.수금반영일자
							AND		보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
						) 

	 
	 CREATE NONCLUSTERED INDEX idx_01 ON #계약_수금업로드(수금반영일자, 보험사코드, 증권번호, 납입회차, 수금번호);

	-- 최종월도에 맞춰 납입회차 셋팅
	/*UPDATE	A
	SET		납입회차 = (CASE	WHEN ISNULL(이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01'), 0) = 0
								THEN
									A.납입회차
								ELSE
									이전최종납입회차 + DATEDIFF(MONTH, B.이전최종월도 + '01', 최종월도 + '01')
								END)
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			(
				SELECT	MAX(납입회차) AS 이전최종납입회차
						,MAX(최종월도) AS 이전최종월도
						,보험사코드
						,증권번호
				FROM	계약_수금마스터 (nolock)
				WHERE	수금반영일자 < @수금반영일자 
				  and   보험사코드 = @보험사코드
				  and   isdate(최종월도+'01')=1 
				GROUP BY 보험사코드, 증권번호
			) AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	WHERE	A.납입방법 <> '일시납'
	 */
	/* 2) 선납 처리 부분 끝 */

	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 시작 */
	UPDATE	A
	SET		입금보험료 = (CASE	ISNULL(K.계약상태, A.납입방법)	WHEN '월납'		THEN 입금보험료
																WHEN '2월납'	THEN FLOOR(입금보험료 / 2)
																WHEN '3월납'	THEN FLOOR(입금보험료 / 3)
																WHEN '4월납'	THEN FLOOR(입금보험료 / 4)
																WHEN '6월납'	THEN FLOOR(입금보험료 / 6)
																WHEN '8월납'	THEN FLOOR(입금보험료 / 8)
																WHEN '36회납'	THEN FLOOR(입금보험료 / 36)
																WHEN '연납'		THEN FLOOR(입금보험료 / 12)
																WHEN '년납'		THEN FLOOR(입금보험료 / 12)
																WHEN '일시납'	THEN 입금보험료
																ELSE 0 END)
	FROM	#계약_수금업로드 AS A
	LEFT OUTER JOIN
			계약_계약상태값관리 AS K(nolock)
	ON		A.보험사코드 = K.보험사코드
	AND		A.납입방법 = K.원수사계약상태
	AND		K.구분 = '납방'

	-- 보험료는 그냥 입금보험료와 동일하게 함..
	/*UPDATE	A
	SET		보험료 = 입금보험료
	FROM	#계약_수금업로드 AS A
	*/
	/* 3) 월납에 따른 반영후 입금보험료 처리 부분 끝 */

	-- 수금사원코드 셋팅
	 update a 
	    set 수금사원코드 = sa.사원코드 
	   from #계약_수금업로드 a
	   inner join 사원_사용인코드 sa(nolock) on A.수금사용인 = sa.사용인코드 and sa.보험사코드 = @보험사코드 -- and sa.종료일자 ='99991231'

  -- alter table 계약_수금마스터 
  --  add 수금번호 int null

  -- 대상이 있을때만 반영되게....임시로 하나 받는다...
  SELECT	 수금반영일자  
			,보험사코드
			,증권번호
			,납입회차 
			,보험료
			,입금보험료 
			,최종월도
			,최종입금일
			,수금사용인
			,수금사원코드
			,수금번호 
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	into #tmp_수금마스터
	FROM	#계약_수금업로드 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
							and     최종월도 = A.최종월도
						)
	 and A.납입회차 <> 0

	-- 4) 수금마스터 Insert 처리
	INSERT INTO 계약_수금마스터(수금반영일자, 보험사코드, 증권번호, 납입회차,   보험료, 입금보험료, 최종월도, 최종입금일,수금인사용인, 수금인사번,
	                            수금번호, 등록사원코드, 수정사원코드)
	select * from #tmp_수금마스터
	/*
	SELECT	 수금반영일자  
			,보험사코드
			,증권번호
			,납입회차 
			,보험료
			,입금보험료 
			,최종월도
			,최종입금일
			,수금사용인
			,수금사원코드
			,수금번호 
			,@등록사원코드 AS 등록사원코드
			,@등록사원코드 AS 수정사원코드
	FROM	#계약_수금업로드 AS A
	WHERE	NOT EXISTS (
							SELECT	'X'
							FROM	계약_수금마스터(nolock)
							WHERE	보험사코드 = A.보험사코드
							AND		증권번호 = A.증권번호
							AND		납입회차 = A.납입회차
							and     최종월도 = A.최종월도
						)
	 and A.납입회차 <> 0
	 */
	--ORDER BY 증권번호, 납입회차 DESC

	-- 5) 보유계약 항목에 UPDATE 처리 (가장 높은 납입회차로 보유계약의 최종월도, 최종납입일, 납입회차 반영)
	UPDATE	A
	SET		최종납입월도	= (CASE WHEN ISNULL(B.최종월도, '') = '' THEN A.최종납입월도 ELSE B.최종월도 END)
			,최종납입일		= (CASE WHEN ISNULL(B.최종입금일, '') = '' THEN
			                                                             (case when A.보험사코드='ISR201' then '' else A.최종납입일 end) -- KB손보 납입일자가 없으면, 없는데로 반영
																	    ELSE B.최종입금일 
																		END) 
			,최종납입회차	= (CASE WHEN ISNULL(B.납입회차, '') in ('',0) THEN A.최종납입회차 ELSE B.납입회차 END)
			-- case when a.납입회차 = 0 then b.납입회차 else a.납입회차 end
			,수정사원코드	= @등록사원코드
			,수정일자		= GETDATE()
	FROM	계약마스터 AS A
	INNER JOIN
			#tmp_수금마스터 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	AND		B.납입회차 = (
							SELECT	MAX(납입회차)
							FROM	#계약_수금업로드
							WHERE	수금반영일자 = B.수금반영일자
							AND		보험사코드 = B.보험사코드
							AND		증권번호 = B.증권번호
						)
    
    -- 2020-12-30 추가,백지수과장, KDB생명 0회차는 이력없이 계약에 일자,월도 반영요청(납입종료건 수금상태 처리용)
    -- 5-2) KDB생명 0회차 반영
    IF @보험사코드 = 'ISR105'
    BEGIN
        SELECT  수금반영일자
                ,보험사코드
                ,증권번호
                ,납입회차
                ,최종월도
                ,최종입금일
                ,@등록사원코드 AS 등록사원코드
                ,@등록사원코드 AS 수정사원코드
        INTO    #TMP_수금마스터_KDB생명
        FROM    #계약_수금업로드 AS A
        WHERE   보험사코드 = 'ISR105'
        AND     NOT EXISTS (
                    SELECT	'X'
                    FROM    계약_수금마스터(NOLOCK)
                    WHERE   보험사코드 = A.보험사코드
                    AND     증권번호 = A.증권번호
                    AND     납입회차 = A.납입회차
                    AND     최종월도 = A.최종월도
        )
        AND A.납입회차 = 0

        -- 보유계약 UPDATE(최종월도, 최종납입일), 회차는 적용하지 않음
        UPDATE  A
        SET     최종납입월도 = (CASE WHEN ISNULL(B.최종월도, '') = '' THEN A.최종납입월도 ELSE B.최종월도 END)
                ,최종납입일  = (CASE WHEN ISNULL(B.최종입금일, '') = '' THEN A.최종납입일 ELSE B.최종입금일 END) 
                ,수정사원코드 = @등록사원코드
                ,수정일자 = GETDATE()
        FROM    계약마스터 AS A
        INNER JOIN
                #TMP_수금마스터_KDB생명 AS B
        ON      A.보험사코드 = B.보험사코드
        AND     A.증권번호 = B.증권번호
    END -- END OF IF

	-- 6) 매칭된 건은 반영여부 '0'  => 보유계약에 없는것...
	UPDATE	A
	SET		누락계약여부 = 0
	FROM	#계약_수금업로드 AS A
	INNER JOIN
			계약마스터 AS B(nolock)
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호

	-- 7) 매칭되지 않은 건은 사유 사항 입력
	UPDATE	A
	SET		계약미반영사유	= '보유계약 비매칭'
	FROM	#계약_수금업로드 AS A
	WHERE	누락계약여부 = 1

	
	-- 8-1) 수금마스터에 반영안된것....
	 update a set 계약반영여부 ='Y'   -- 실제, 수금반영된것만...처리....
	  from #계약_수금업로드 AS A
	  inner join 계약_수금마스터 b(nolock) on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and a.수금번호 = b.수금번호 
	   


	-- 8) 계약_수금업로드 테이블에 반영여부 및 계약미반영사유 UPDATE 처리
	UPDATE	A
	SET		 계약반영여부	= B.계약반영여부
			,계약미반영사유	= B.계약미반영사유
			,누락계약여부   = B.누락계약여부 
			,수금인사번 = B.수금사원코드
	FROM	계약_수금업로드 AS A
	INNER JOIN
			#계약_수금업로드 AS B
	ON		A.보험사코드 = B.보험사코드
	AND		A.증권번호 = B.증권번호
	AND		A.수금번호 = B.수금번호 
	--WHERE	A.수금번호 = B.수금번호 
	--  and A.수금반영일자 = B.수금반영일자

	DROP TABLE #계약_수금업로드;
	 
	
	-- 2.대량작업로그생성작업 ==> 종료시..
	exec P_SY_대량작업이력생성 'e', @A_프로시져명 , @A_작업명, @A_작업사원, @Rtn_일련번호,'수금반영', @tmp_일련번호 output  
  

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END