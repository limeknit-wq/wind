-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.14
-- Description:	조직별 사원 출석 리스트

--  EXEC P_OrgEmpAttendanceList_조직별사원출석리스트 '0000000001','201610',''
-- =============================================
CREATE PROCEDURE [dbo].[P_OrgEmpAttendanceList_조직별사원출석리스트]
@점포코드		AS NVARCHAR(10)
, @조회년월		AS NVARCHAR(6)
, @사원코드		AS NVARCHAR(10)

AS

BEGIN
	 
	SET NOCOUNT ON;
	

	/***********************************************************************************************************************************************************************************
	 0.임시테이블 생성
	***********************************************************************************************************************************************************************************/
	CREATE TABLE #TEMP_출석리스트(  
	사원코드		VARCHAR(10)
	,[1일]			INT DEFAULT	0
	,[2일]			INT DEFAULT	0
	,[3일]			INT DEFAULT	0
	,[4일]			INT DEFAULT	0
	,[5일]			INT DEFAULT	0
	,[6일]			INT DEFAULT	0
	,[7일]			INT DEFAULT	0
	,[8일]			INT DEFAULT	0
	,[9일]			INT DEFAULT	0
	,[10일]			INT DEFAULT	0
	,[11일]			INT DEFAULT	0
	,[12일]			INT DEFAULT	0
	,[13일]			INT DEFAULT	0
	,[14일]			INT DEFAULT	0
	,[15일]			INT DEFAULT	0
	,[16일]			INT DEFAULT	0
	,[17일]			INT DEFAULT	0
	,[18일]			INT DEFAULT	0
	,[19일]			INT DEFAULT	0
	,[20일]			INT DEFAULT	0
	,[21일]			INT DEFAULT	0
	,[22일]			INT DEFAULT	0
	,[23일]			INT DEFAULT	0
	,[24일]			INT DEFAULT	0
	,[25일]			INT DEFAULT	0
	,[26일]			INT DEFAULT	0
	,[27일]			INT DEFAULT	0
	,[28일]			INT DEFAULT	0
	,[29일]			INT DEFAULT	0
	,[30일]			INT DEFAULT	0
	,[31일]			INT DEFAULT 0

	)

	/***********************************************************************************************************************************************************************************
	 1. 출석자료
	***********************************************************************************************************************************************************************************/
 
	SELECT SY.사원번호
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '01' THEN 1 ELSE 0 END	[1일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '02' THEN 1 ELSE 0 END	[2일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '03' THEN 1 ELSE 0 END	[3일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '04' THEN 1 ELSE 0 END	[4일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '05' THEN 1 ELSE 0 END	[5일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '06' THEN 1 ELSE 0 END	[6일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '07' THEN 1 ELSE 0 END	[7일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '08' THEN 1 ELSE 0 END	[8일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '09' THEN 1 ELSE 0 END	[9일]	
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '10' THEN 1 ELSE 0 END	[10일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '11' THEN 1 ELSE 0 END	[11일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '12' THEN 1 ELSE 0 END	[12일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '13' THEN 1 ELSE 0 END	[13일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '14' THEN 1 ELSE 0 END	[14일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '15' THEN 1 ELSE 0 END	[15일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '16' THEN 1 ELSE 0 END	[16일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '17' THEN 1 ELSE 0 END	[17일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '18' THEN 1 ELSE 0 END	[18일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '19' THEN 1 ELSE 0 END	[19일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '20' THEN 1 ELSE 0 END	[20일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '21' THEN 1 ELSE 0 END	[21일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '22' THEN 1 ELSE 0 END	[22일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '23' THEN 1 ELSE 0 END	[23일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '24' THEN 1 ELSE 0 END	[24일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '25' THEN 1 ELSE 0 END	[25일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '26' THEN 1 ELSE 0 END	[26일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '27' THEN 1 ELSE 0 END	[27일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '28' THEN 1 ELSE 0 END	[28일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '29' THEN 1 ELSE 0 END	[29일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '30' THEN 1 ELSE 0 END	[30일]
	,		CASE WHEN ISNULL(RIGHT(SY.출석일자,2),'') = '31' THEN 1 ELSE 0 END	[31일]

	INTO	#TEMP_임시자료
	FROM	SY_출석관리 SY 
	WHERE	SY.출석일자 LIKE @조회년월 + '%'
 

	INSERT INTO	#TEMP_출석리스트
	SELECT	사원번호
	,		MAX([1일])	AS [1일]	
	,		MAX([2일])	AS [2일]	
	,		MAX([3일])	AS [3일]	
	,		MAX([4일])	AS [4일]	
	,		MAX([5일])	AS [5일]	
	,		MAX([6일])	AS [6일]	
	,		MAX([7일])	AS [7일]	
	,		MAX([8일])	AS [8일]	
	,		MAX([9일])	AS [9일]	
	,		MAX([10일]) AS [10일]
	,		MAX([11일]) AS [11일]
	,		MAX([12일]) AS [12일]
	,		MAX([13일]) AS [13일]
	,		MAX([14일]) AS [14일]
	,		MAX([15일]) AS [15일]
	,		MAX([16일]) AS [16일]
	,		MAX([17일]) AS [17일]
	,		MAX([18일]) AS [18일]
	,		MAX([19일]) AS [19일]
	,		MAX([20일]) AS [20일]
	,		MAX([21일]) AS [21일]
	,		MAX([22일]) AS [22일]
	,		MAX([23일]) AS [23일]
	,		MAX([24일]) AS [24일]
	,		MAX([25일]) AS [25일]
	,		MAX([26일]) AS [26일]
	,		MAX([27일]) AS [27일]
	,		MAX([28일]) AS [28일]
	,		MAX([29일]) AS [29일]
	,		MAX([30일]) AS [30일]
	,		MAX([31일]) AS [31일]
 

	FROM	#TEMP_임시자료
	GROUP BY 사원번호

	/***********************************************************************************************************************************************************************************
	 1. 최종결과
	***********************************************************************************************************************************************************************************/


	-- 해당월 마지막일자
	SELECT RIGHT(CONVERT(varchar(10),DATEADD(MONTH,1,CONVERT(smalldatetime,CONVERT(char(6),@조회년월+'01',112)+'01'))-1,121),2) as 마지막일자



	-- 리스트
	SELECT	HM.단축본부명 as 본부명
	,		HM.지사명
	,		HM.점포명		
	,		HM.사원코드
	,		HM.사원명
	,		HM.직책
	--,		HM.재직여부

	,		ISNULL([1일],0)+ISNULL([2일],0)+ISNULL([3일],0)+ISNULL([4일],0)+ISNULL([5일],0)+ISNULL([6일],0)+ISNULL([7일],0)+ISNULL([8일],0)+ISNULL([9일],0)+ISNULL([10일],0)+ISNULL([11일],0)+ISNULL([12일],0)
			+ISNULL([13일],0)+ISNULL([14일],0)+ISNULL([15일],0)+ISNULL([16일],0)+ISNULL([17일],0)+ISNULL([18일],0)+ISNULL([19일],0)+ISNULL([20일],0)+ISNULL([21일],0)+ISNULL([22일],0)+ISNULL([23일],0)
			+ISNULL([24일],0)+ISNULL([25일],0)+ISNULL([26일],0)+ISNULL([27일],0)+ISNULL([28일],0)+ISNULL([29일],0)+ISNULL([30일],0)+ISNULL([31일],0) 	AS 출석일수

	,		ISNULL(SY.[1일]	,0) AS [1일]	
	,		ISNULL(SY.[2일]	,0) AS [2일]	
	,		ISNULL(SY.[3일]	,0) AS [3일]	
	,		ISNULL(SY.[4일]	,0) AS [4일]	
	,		ISNULL(SY.[5일]	,0) AS [5일]	
	,		ISNULL(SY.[6일]	,0) AS [6일]	
	,		ISNULL(SY.[7일]	,0) AS [7일]	
	,		ISNULL(SY.[8일]	,0) AS [8일]	
	,		ISNULL(SY.[9일]	,0) AS [9일]	
	,		ISNULL(SY.[10일],0) AS [10일]
	,		ISNULL(SY.[11일],0) AS [11일]
	,		ISNULL(SY.[12일],0) AS [12일]
	,		ISNULL(SY.[13일],0) AS [13일]
	,		ISNULL(SY.[14일],0) AS [14일]
	,		ISNULL(SY.[15일],0) AS [15일]
	,		ISNULL(SY.[16일],0) AS [16일]
	,		ISNULL(SY.[17일],0) AS [17일]
	,		ISNULL(SY.[18일],0) AS [18일]
	,		ISNULL(SY.[19일],0) AS [19일]
	,		ISNULL(SY.[20일],0) AS [20일]
	,		ISNULL(SY.[21일],0) AS [21일]
	,		ISNULL(SY.[22일],0) AS [22일]
	,		ISNULL(SY.[23일],0) AS [23일]
	,		ISNULL(SY.[24일],0) AS [24일]
	,		ISNULL(SY.[25일],0) AS [25일]
	,		ISNULL(SY.[26일],0) AS [26일]
	,		ISNULL(SY.[27일],0) AS [27일]
	,		ISNULL(SY.[28일],0) AS [28일]
	,		ISNULL(SY.[29일],0) AS [29일]
	,		ISNULL(SY.[30일],0) AS [30일]
	,		ISNULL(SY.[31일],0) AS [31일]

	FROM	사원마스터V												HM WITH(NOLOCK)
			LEFT OUTER JOIN #TEMP_출석리스트								SY WITH(NOLOCK) ON HM.사원코드 = SY.사원코드
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@조회년월)	CD				ON HM.팀 = CD.점포코드

	WHERE	HM.사원코드	LIKE @사원코드 +'%'
	AND		ISNULL(HM.퇴직여부,'F') = 'F'
	
	ORDER BY CD.순서3, HM.사원코드
 
END

