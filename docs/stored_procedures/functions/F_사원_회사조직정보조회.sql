-- Type: SQL_TABLE_VALUED_FUNCTION


/* ============================================================ */
/* 작성일   :   2016.04.26                                      */
/* 작성자   :			                                        */
/* 설명     :   사원의 회사 조직 정보 조회						*/
/* 변경이력 :                                                   */
/*                                                              */
/* ============================================================ */
/* ============================================================ */
/*                                                              */
/* SET SHOWPLAN_ALL ON;											*/
/* SELECT * FROM [dbo].[F_사원_회사조직정보조회] ( '' );		*/
/* SET SHOWPLAN_ALL OFF;										*/
/*                                                              */
/* ============================================================ */


CREATE FUNCTION [dbo].[F_사원_회사조직정보조회]
(
		@사원코드				NVARCHAR(10) -- 사원번호
)

RETURNS @Return_Table TABLE 
(
		No1						NVARCHAR(50),
		회사코드				NVARCHAR(20),
		회사명					NVARCHAR(50),
		본부코드				NVARCHAR(20),
		본부명					NVARCHAR(50),
		지사코드				NVARCHAR(20),
		지사명					NVARCHAR(50),
		지점코드				NVARCHAR(20),
		지점명					NVARCHAR(50),
		팀						NVARCHAR(20),
		팀명					NVARCHAR(50),
		소속					NVARCHAR(200)
)

AS
BEGIN

	DECLARE  @점포코드			NVARCHAR(20)
			,@회사코드			NVARCHAR(20)
			,@본부				NVARCHAR(20)
			,@지사				NVARCHAR(20)
			,@지점				NVARCHAR(20)
			,@팀				NVARCHAR(20);
			
	SELECT
			@점포코드 = 점포코드
		   ,@팀 = 팀
	FROM
			사원마스터
	WHERE
			사원코드 = @사원코드

	SELECT
			@회사코드 = 회사코드
		   ,@본부 = 본부
		   ,@지사 = 지사
		   ,@지점 = 지점
	FROM
			점포마스터
	WHERE
			점포코드 = @점포코드

	INSERT INTO @Return_Table
	(
			No1, 회사코드, 회사명, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 팀, 팀명, 소속
	)
	SELECT 
			TB1.No1,
			TB1.회사코드,
			TB1.회사명,
			TB2.본부코드,
			TB2.본부명,
			TB3.지사코드,
			TB3.지사명,
			TB4.지점코드,
			TB4.지점명,
			TB5.팀,
			TB5.팀명,
			TB2.본부명 + ' ' + TB3.지사명 + '>' + TB4.지점명 + '>' + TB5.팀명 AS 소속
	FROM
			(SELECT '1' No1, 점포코드 회사코드, 점포명 회사명 
			 FROM 점포마스터
			 WHERE 점포코드 = @회사코드)						TB1,
			(SELECT '1' No1, 점포코드 본부코드, 점포명 본부명
			 FROM 점포마스터
			 WHERE 점포코드 = @본부)							TB2,
			(SELECT '1' No1, 점포코드 지사코드, 점포명 지사명 
			 FROM 점포마스터
			 WHERE 점포코드 = @지사)							TB3,
			(SELECT '1' No1, 점포코드 지점코드, 점포명 지점명 
			 FROM 점포마스터
			 WHERE 점포코드 = @지점)							TB4,
			(SELECT '1' No1, 점포코드 팀, 점포명 팀명 
			 FROM 점포마스터
			 WHERE 점포코드 = @팀)								TB5
	WHERE
			TB1.No1 = TB2.No1
			and TB2.No1 = TB3.No1
			and TB3.No1 = TB4.No1
			and TB4.No1 = TB5.No1
			and TB5.No1 = TB1.No1
	
	IF @팀 IS NULL 
		BEGIN
			INSERT INTO @Return_Table
			(
					No1, 회사코드, 회사명, 본부코드, 본부명, 지사코드, 지사명, 지점코드, 지점명, 소속
			)
			SELECT 
					TB1.No1,
					TB1.회사코드,
					TB1.회사명,
					TB2.본부코드,
					TB2.본부명,
					TB3.지사코드,
					TB3.지사명,
					TB4.지점코드,
					TB4.지점명,
					TB2.본부명 + ' ' + TB3.지사명 + '>' + TB4.지점명 AS 소속
			FROM
					(SELECT '1' No1, 점포코드 회사코드, 점포명 회사명
					 FROM 점포마스터
					 WHERE 점포코드 = @회사코드)							TB1,
					(SELECT '1' No1, 점포코드 본부코드, 점포명 본부명
					 FROM 점포마스터
					 WHERE 점포코드 = @본부)								TB2,
					(SELECT '1' No1, 점포코드 지사코드, 점포명 지사명 
					 FROM 점포마스터
					 WHERE 점포코드 = @지사)								TB3,
					(SELECT '1' No1, 점포코드 지점코드, 점포명 지점명 
					 FROM 점포마스터
					 WHERE 점포코드 = @지점)								TB4
			WHERE
					TB1.No1 = TB2.No1
					and TB2.No1 = TB3.No1
					and TB3.No1 = TB4.No1
					and TB4.No1 = TB1.No1
		END
	
	RETURN

END


