-- =============================================
-- Author:		ic,Kim
-- Create date: 2018.10.18
-- Description:	사원 내근자 리스트 - 조회

-- P_SawonDeskDutyListF_내근현황 '0000000001', '', '', '', '', 'T', 'F', 'F', 'F', '2018', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_내근현황](
	  @점포코드				VARCHAR(10)	= ''
	, @사원코드				VARCHAR(10)	= ''
	, @사원명				VARCHAR(50)	= ''
	, @직책코드				VARCHAR(10)	= ''
	, @위해촉구분			VARCHAR(20)	= '' -- 위촉, 해촉
	, @내근여부				VARCHAR(1)	= ''
	, @사대보험가입여부		VARCHAR(1)	= ''
	, @장애인여부			VARCHAR(1)	= ''
	, @고용촉진대상자여부	VARCHAR(1)	= ''
	, @조회기준년	        VARCHAR(4)  = ''
	, @조회구분				VARCHAR(1)	= ''
)
AS
BEGIN
	SET QUOTED_IDENTIFIER ON;
	SET NOCOUNT ON;

	SELECT	@사원코드			= ISNULL(@사원코드, '')
	SELECT	@사원명				= ISNULL(@사원명, '')
	SELECT	@직책코드			= ISNULL(@직책코드, '')
	SELECT	@위해촉구분			= ISNULL(@위해촉구분, '')
	SELECT	@내근여부			= ISNULL(@내근여부, 'F')
	SELECT	@사대보험가입여부	= ISNULL(@사대보험가입여부, 'F')
	SELECT	@장애인여부			= ISNULL(@장애인여부, 'F')
	SELECT	@고용촉진대상자여부	= ISNULL(@고용촉진대상자여부, 'F')
	SELECT	@조회기준년			= ISNULL(@조회기준년, '')
	 
	-- 리스트 임시 생성
	SELECT	A.본부명															AS 본부
			, A.지사명															AS 지사
			, A.지점명															AS 지점
			, A.사원코드														AS 사원코드
			, A.사원명															AS 사원명
			, A.주민번호														AS 주민번호
			, ISNULL(A.직책코드, '')											AS 직책코드
			, A.직책															AS 직책
			, A.재직구분명														AS 재직구분명
			, CASE WHEN SD.내근여부				= 'T' THEN '1' ELSE '0' END		AS 내근여부
			, CASE WHEN SD.사대보험가입여부		= 'T' THEN '1' ELSE '0' END		AS 사대보험가입여부
			, SD.사대보험가입일자												AS 사대보험가입일자
			, CASE WHEN SD.장애인여부			= 'T' THEN '1' ELSE '0' END		AS 장애인여부
			, CASE WHEN SD.고용촉진대상자여부	= 'T' THEN '1' ELSE '0' END		AS 고용촉진대상자여부
			, ISNULL(SD.연차, 0)												AS 연차
			, DATEDIFF(YEAR, A.입사일자, @조회기준년) + 1						AS 입사년차
			, DT.순서3															AS 순서3
            , A.입사일자 -- 20180619 추가
			, case when (SUBSTRing(주민번호, 7, 1) = '3' OR SUBSTRing(주민번호, 7, 1) = '4') then '20' else '19' end + left(주민번호, 6 ) 생년월일
			, FLOOR(CAST(DATEDIFF(DAY,case when (SUBSTRing(주민번호, 7, 1) = '3' OR SUBSTRing(주민번호, 7, 1) = '4') then '20' else '19' end + left(주민번호, 6 ),GETDATE()) AS INTEGER)/365.2422) 만나이
			, NW.당해년도급여
			, BW.작년급여
	INTO	#tmp_사원리스트
	FROM	사원마스터v AS A (NOLOCK) 
			INNER JOIN F_ORG_TopDown(@점포코드) AS DT
			ON A.직상점포코드 = DT.점포코드
			LEFT OUTER JOIN 사원_상세1 AS SD (NOLOCK)
			ON A.사원코드 = SD.사원코드
			left outer join (
			    select 사원코드, max(급여) 당해년도급여 
				    from 사원_내근_급여관리(nolock) 
					 where @조회기준년 between left(근로계약시작일자,4) and left(근로계약종료일자,4)
	             group by 사원코드 
	            ) NW on A.사원코드 = NW.사원코드 
			left outer join (
			    select 사원코드, max(급여) 작년급여 
				    from 사원_내근_급여관리(nolock) 
					 where convert(varchar(4),dateadd(yy,-1,@조회기준년+'0101'),112) between left(근로계약시작일자,4) and left(근로계약종료일자,4)
	             group by 사원코드 
	            ) BW on A.사원코드 = BW.사원코드
			
	WHERE	DT.점포코드	IS NOT NULL
	AND		A.사원코드	NOT IN ('130001', '130002', 'ADMIN')
	AND		A.사원코드	LIKE @사원코드	+ '%'
	AND		A.사원명	LIKE @사원명	+ '%'

	AND		CASE WHEN @직책코드				= ''	THEN '1' ELSE A.직책코드				END
	=		CASE WHEN @직책코드				= ''	THEN '1' ELSE @직책코드					END

	AND		CASE WHEN @내근여부				= 'F'	THEN '1' ELSE SD.내근여부				END
	=		CASE WHEN @내근여부				= 'F'	THEN '1' ELSE @내근여부					END

	AND		CASE WHEN @사대보험가입여부		= 'F'	THEN '1' ELSE SD.사대보험가입여부		END
	=		CASE WHEN @사대보험가입여부		= 'F'	THEN '1' ELSE @사대보험가입여부			END

	AND		CASE WHEN @장애인여부			= 'F'	THEN '1' ELSE SD.장애인여부				END
	=		CASE WHEN @장애인여부			= 'F'	THEN '1' ELSE @장애인여부				END

	AND		CASE WHEN @고용촉진대상자여부	= 'F'	THEN '1' ELSE SD.고용촉진대상자여부		END
	=		CASE WHEN @고용촉진대상자여부	= 'F'	THEN '1' ELSE @고용촉진대상자여부		END
	 

	IF @조회구분 = 'C'
	BEGIN
		UPDATE	A
		SET		연차 = CASE	WHEN 입사년차 <= 3
							THEN
								-- 3년근무까지 현재일자, ex) 1.1일 기준, 3년차까지 기본 15일
								15
							WHEN 입사년차 = 4 
							THEN
								-- 3년이상 근무시 첫 4년차는 기본 15 + 1
								16
							WHEN 입사년차 > 4
							THEN
								-- 3년이후 2년마다 + 1, Max 25 일까지
								CASE	WHEN (15 + FLOOR((입사년차 - 3) / 2)) > 25
										THEN
											25
										ELSE
											(15 + FLOOR((입사년차 - 3) / 2))
										END
							ELSE
								0
							END
		FROM	#tmp_사원리스트 AS A
		WHERE	내근여부 = '1'
	END


	-- 연차사용한일수 구하기
	IF @조회기준년 = ''
	BEGIN
		SELECT @조회기준년 = CONVERT(VARCHAR(4), GETDATE(), 112)
	END

	SELECT	사원코드, SUM(CASE WHEN 연차구분 = 'A' THEN 1 ELSE 0.5 END) AS 사용연차
	INTO	#tmp_사용연차
	FROM	사원_연차관리 (NOLOCK)
	WHERE	연차년도 = @조회기준년
	GROUP BY 사원코드


	-- 위해촉 구분 => F : 위촉 / T : 해촉
	IF @위해촉구분 <> ''
	BEGIN
		IF @위해촉구분 = '위촉'
		BEGIN
			SELECT	본부, 지사, 지점, A.사원코드, 사원명, 주민번호, 직책코드, 직책, 재직구분명
					, case when 내근여부='1' then 'T' else 'F' end 내근여부
					, case when 사대보험가입여부='1' then 'T' else 'F' end 사대보험
					, 사대보험가입일자
					, case when 장애인여부='1' then 'T' else 'F' end 장애인여부 
					, case when 고용촉진대상자여부='1' then 'T' else 'F' end 고용촉진대상자여부 
					, 연차, 입사년차 as 근속년수, ISNULL(B.사용연차, 0) AS 사용연차, (연차 - ISNULL(B.사용연차, 0)) AS 남은연차
                    , A.입사일자
					, A.생년월일
				    , A.만나이  
					, A.당해년도급여
					, A.작년급여
			FROM	#tmp_사원리스트 AS A
					LEFT OUTER JOIN #tmp_사용연차 AS B
					ON A.사원코드 = B.사원코드 
			WHERE	재직구분명 in ('위촉', '재직')
			ORDER BY A.직책코드,순서3, 사원명
		END
		ELSE
		BEGIN
			SELECT	본부, 지사, 지점, A.사원코드, 사원명, 주민번호, 직책코드, 직책, 재직구분명
					, case when 내근여부='1' then 'T' else 'F' end 내근여부
					, case when 사대보험가입여부='1' then 'T' else 'F' end 사대보험
					, 사대보험가입일자
					, case when 장애인여부='1' then 'T' else 'F' end 장애인여부 
					, case when 고용촉진대상자여부='1' then 'T' else 'F' end 고용촉진대상자여부 
			        , 연차, 입사년차 as 근속년수, ISNULL(B.사용연차, 0) AS 사용연차, (연차 - ISNULL(B.사용연차, 0)) AS 남은연차
                    , A.입사일자
					, A.생년월일
				    , A.만나이  
					, A.당해년도급여
					, A.작년급여
			FROM	#tmp_사원리스트 AS A
					LEFT OUTER JOIN #tmp_사용연차 AS B
					ON A.사원코드 = B.사원코드 
			WHERE	재직구분명 in ('해촉', '퇴직')
			ORDER BY A.직책코드,순서3, 사원명
		END
	END
	ELSE
	BEGIN
		SELECT	본부, 지사, 지점, A.사원코드, 사원명, 주민번호, 직책코드, 직책, 재직구분명
				, case when 내근여부='1' then 'T' else 'F' end 내근여부
				, case when 사대보험가입여부='1' then 'T' else 'F' end 사대보험
				, 사대보험가입일자
				, case when 장애인여부='1' then 'T' else 'F' end 장애인여부 
				, case when 고용촉진대상자여부='1' then 'T' else 'F' end 고용촉진대상자여부 
		        , 연차, 입사년차 as 근속년수, ISNULL(B.사용연차, 0) AS 사용연차, (연차 - ISNULL(B.사용연차, 0)) AS 남은연차
                , A.입사일자
				, A.생년월일
				, A.만나이 
				, A.당해년도급여
				, A.작년급여 
		FROM	#tmp_사원리스트 AS A
				LEFT OUTER JOIN #tmp_사용연차 AS B
				ON A.사원코드 = B.사원코드 
		ORDER BY A.직책코드,순서3, 사원명
	END
END
