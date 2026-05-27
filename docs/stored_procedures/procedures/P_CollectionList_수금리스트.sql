
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.01
-- DescriptiON:	수금리스트 리포트 (본사)
-- select * from 계약_수금마스터 where 증권번호 = '100008028700' and 업적년월 = '201612'
-- EXEC P_CollectionList_수금리스트 N'0000000001','S','201906','','','','','','','','','','0','999'
-- EXEC P_CollectionList_수금리스트 N'0000000001','O','201912','ISR201','','','','','','','','','0','999',''

-- DROP PROC P_CollectionList_수금리스트
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectionList_수금리스트]
	@점포코드		VARCHAR(10)	= ''
	, @관리구분		VARCHAR(1)	= ''
	, @업적년월		VARCHAR(6)	= ''
	, @보험사코드	VARCHAR(10)	= ''
	, @계약자명		VARCHAR(30)	= ''
	, @증권번호		VARCHAR(20)	= ''
	, @수금사원코드	VARCHAR(10)	= ''
	, @모집사원코드	VARCHAR(10)	= ''
	, @최종월도		VARCHAR(6)	= ''
	, @계약상태		VARCHAR(10)	= ''
	, @연체구분		VARCHAR(10)	= ''
	, @수금상태		VARCHAR(10)	= ''
	, @시작회차		VARCHAR(10)	= ''
	, @종료회차		VARCHAR(10)	= ''
	, @피보험자명   VARCHAR(30)	= ''
AS 
BEGIN
	SET QUOTED_IDENTIFIER ON   
	SET NOCOUNT ON;

	CREATE TABLE #계약_수금데이터(
		업적년월			varchar(8)
		, 보험사코드		varchar(15)
		, 증권번호			varchar(20)
		, 납입회차			int
		, 도래회차			int
		, 수금반영일자		varchar(10)
		, 상품명            varchar(100)
		--, 관리_점포명		varchar(100)
		--, 관리_팀명			varchar(100)
		--, 관리인사번		varchar(50)
		--, 관리인사원명		varchar(50)
		, 모집_점포명		varchar(100)
		, 모집_팀명			varchar(100)
		, 모집인사용인		varchar(50)
		, 모집인사번		varchar(50)
		, 모집인사원명		varchar(50)
		, 수금_점포명		varchar(100)
		, 수금_팀명			varchar(100)
		, 수금인사용인		varchar(50)
		, 수금인사원코드	varchar(50)
		, 수금인사원명		varchar(50)
		, 계약자명			varchar(50)
		, 보험료			numeric(18, 0)
		, 입금보험료		numeric(18, 0)
		, 최종월도			varchar(8)
		, 수금상태			varchar(50)
		, 계약상태			varchar(50)
		, 원수사계약상태	varchar(50)
		, 최종입금일		varchar(8)
		, 수금방법			varchar(50)
		, 계약일자			varchar(10)
		, 이체일자			varchar(10)
		, 계약자연락처		varchar(30)
		, 총환산P			numeric(18, 0)
		, 주피보험자명		varchar(50)
		, 수정일자			varchar(10)
	)
	-- CREATE NONCLUSTERED INDEX aa_idx on #계약_수금데이터(업적년월, 보험사코드, 수금반영일자, 납입회차, 증권번호, 관리인사번, 수금인사원코드, 계약자명, 최종월도, 수금상태, 계약상태)

	DECLARE
		@n보험사코드		VARCHAR(6)
		, @n수금반영일자	VARCHAR(8) 
		, @MSG				VARCHAR(100);

    IF ISNULL(@연체구분,'') = ''   SET @연체구분 = '00';
	IF ISNULL(@보험사코드,'') = '' SET @보험사코드 = '';


	if @보험사코드 in ('','ISR1','ISR2') 
	begin
	    SET @MSG = '수금데이터가 많아서, 보험사를 선택하셔야 합니다.!'

		RAISERROR(@MSG, 16, -1)
		RETURN
	end
/*
	IF isnull(@보험사코드, '') = ''
	BEGIN
		SET @MSG = '보험사를 선택하세요!'

		RAISERROR(@MSG, 16, -1)
		RETURN
	END
	*/
	 

	-- 건별중 최종마지막 작업일자
	SELECT	CONVERT(VARCHAR(22), DATEADD(DAY, 0, MAX(수정일자)), 120) + ' 현재' AS 최종수정일
  	FROM	계약_수금마스터 (NOLOCK)   -- 65,103,728
	WHERE	left(수금반영일자,6) =   @업적년월
	 
	AND		CASE @보험사코드	WHEN ''		THEN LEFT(보험사코드, 3)
								WHEN 'ISR1'	THEN LEFT(보험사코드, 4)
								WHEN 'ISR2' THEN LEFT(보험사코드, 4)
								ELSE
									보험사코드
								END
	=
			CASE @보험사코드	WHEN ''		THEN 'ISR'
								WHEN 'ISR1'	THEN LEFT(@보험사코드,4)
								WHEN 'ISR2'	THEN LEFT(@보험사코드,4)
								ELSE
									@보험사코드
								END
			 



		 --	INSERT INTO #계약_수금데이터

			SELECT	A.수금반영일자												AS 업적년월
			,		A.보험사코드											AS 보험사코드
			,		A.증권번호												AS 증권번호
			,		A.납입회차												AS 납입회차
			,		CASE	WHEN ISDATE(A.계약일자) = 1 
					THEN
						DATEDIFF(MM, A.계약일자, (left(A.수금반영일자,6) + '01')) + 1
					ELSE
						''
					END														AS 도래회차

			,		A.수금반영일자											AS 수금반영일자
			,       G.상품명

			/*,		G1.지점명												AS 관리_점포명
			,		G1.팀명													AS 관리_팀명
			,		isnull(G.관리사원코드, '')								AS 관리인사번
			,		isnull(G1.사원명, '')									AS 관리인사원명
			*/
			,		G.모집_지점명											AS 모집_점포명
			,	 	G.모집_팀명												AS 모집_팀명
			,		isnull(G.모집사용인코드, '')							AS 모집인사용인
			,		isnull(G.모집사원코드, '')								AS 모집인사번
			,		isnull(G.모집_사원명, '')								AS 모집인사원명

			,		G.수금_지점명											AS 수금_점포명
			,		G.수금_팀명												AS 수금_팀명
			,		isnull(G.수금사용인코드, '')							AS 수금인사용인
			,		isnull(G.수금사원코드, '')								AS 수금인사원코드
			,		isnull(G.수금_사원명, '')								AS 수금인사원명

			,		CASE	WHEN ISNULL(A.계약자명, '') <> ''
							THEN
								A.계약자명
							ELSE
								G.계약자명
							END												AS 계약자명

			,		A.보험료												AS 보험료
			,		A.입금보험료											AS 입금보험료

			,		A.최종월도												AS 최종월도
			,		G.수납상태												AS 수금상태 
			,		G.계약상태												AS 계약상태
			,		A.원수사계약상태										AS 원수사계약상태
			,		A.최종입금일											AS 최종입금일
			,		A.수금방법												AS 수금방법
			,		ISNULL(CASE	WHEN ISNULL(A.계약일자, '') <> ''
							THEN
								A.계약일자
							ELSE
								G.계약일자
							END	,'')										AS 계약일자 -- 2021.07.28 수정
			--,		A.계약일자												AS 계약일자
									 
			,		G.이체일자												AS 이체일자
			,		A.계약자연락처											AS 계약자연락처

			,		0                   									AS 총환산P
			,       G.주피보험자명                                          AS 주피보험자명
			,		CONVERT(NVARCHAR(8), A.수정일자, 112)					AS 수정일자

			--select count(A.증권번호) 
			FROM	계약_수금마스터 as A WITH (NOLOCK) 

					inner join 계약마스터2v as G (nolock)
					on a.보험사코드 = G.보험사코드
					and a.증권번호 = G.증권번호					 

					INNER JOIN F_ORG_TopDown(@점포코드) as CD
					ON CD.점포코드 = (CASE WHEN @관리구분 = 'O' THEN G.모집_직상점포 ELSE G.수금_직상점포 END)

			WHERE	left(A.수금반영일자,6)	= @업적년월
			  AND	A.보험사코드  = @보험사코드		
			
			 /*AND		CASE @보험사코드	
			                    WHEN ''		THEN LEFT(A.보험사코드, 3)
								WHEN 'ISR1'	THEN LEFT(A.보험사코드, 4)
								WHEN 'ISR2' THEN LEFT(A.보험사코드, 4)
								ELSE
									A.보험사코드
								END
	                 =
		        	CASE @보험사코드	
					            WHEN ''		THEN 'ISR'
								WHEN 'ISR1'	THEN LEFT(@보험사코드,4)
								WHEN 'ISR2'	THEN LEFT(@보험사코드,4)
								ELSE
									@보험사코드
								END
            */
				
			--AND		ISNULL(A.수금반영일자,'')= @n수금반영일자
		/*	 
			AND		(CASE WHEN @시작회차 = '0' AND @종료회차 = '999' THEN '1' ELSE A.납입회차 END )	
					>=					
					(CASE WHEN @시작회차 = '0' AND @종료회차 = '999' THEN '1' ELSE CAST(@시작회차 AS INT) END)
					
			AND		(CASE WHEN @시작회차 = '0' AND @종료회차 = '999' THEN '1' ELSE A.납입회차 END)	
					<=					
					(CASE WHEN @시작회차 = '0' AND @종료회차 = '999' THEN '1' ELSE CAST(@종료회차 AS INT) END)
*/
			AND		(CASE WHEN ISNULL(@증권번호, '') = '' THEN '1' ELSE A.증권번호 END)
					=
					(CASE WHEN ISNULL(@증권번호, '') = '' THEN '1' ELSE @증권번호 END)
				
			AND		(CASE WHEN ISNULL(모집사원코드, '') = '' THEN '1' ELSE G.모집사원코드 END)
					=
					(CASE WHEN ISNULL(모집사원코드, '') = '' THEN '1' ELSE 모집사원코드 END)

			AND		(CASE WHEN ISNULL(@수금사원코드, '') = '' THEN '1' ELSE A.수금인사번 END)
					=
					(CASE WHEN ISNULL(@수금사원코드, '') = '' THEN '1' ELSE @수금사원코드 END)
					
			AND		(CASE WHEN ISNULL(@계약자명, '') = '' THEN '1' ELSE A.계약자명 END)
					=
					(CASE WHEN ISNULL(@계약자명, '') = '' THEN '1' ELSE @계약자명 END)
					
			AND		(CASE WHEN ISNULL(@최종월도, '') = '' THEN '1' ELSE A.최종월도 END)
					=
					(CASE WHEN ISNULL(@최종월도, '') = '' THEN '1' ELSE @최종월도 END)

	        /*
			--MFS GA : 사용하지 않음
			AND		(CASE WHEN ISNULL(@수금상태, '') = '' THEN '1' ELSE A.수금상태 END)
					=
					(CASE WHEN ISNULL(@수금상태, '') = '' THEN '1' ELSE @수금상태 END)
            */

			AND		(CASE WHEN ISNULL(@계약상태, '') = '' THEN '1' ELSE A.계약상태 END)
					=
					(CASE WHEN ISNULL(@계약상태, '') = '' THEN '1' ELSE @계약상태 END)
				
            --피보험자명 추가
			AND		(CASE WHEN ISNULL(@피보험자명, '') = '' THEN '1' ELSE G.주피보험자명 END)
				=	(CASE WHEN ISNULL(@피보험자명, '') = '' THEN '1' ELSE @피보험자명    END)
   
	

	-- 최종결과
	-- SELECT	*
	-- FROM	#계약_수금데이터
END
