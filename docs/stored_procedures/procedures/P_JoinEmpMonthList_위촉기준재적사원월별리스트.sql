-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.07
-- Description:	위촉기준 재적사원 월별 리스트

-- exec P_JoinEmpMonthList_위촉기준재적사원월별리스트 '0000000001','201611'
-- =============================================
CREATE PROCEDURE [dbo].[P_JoinEmpMonthList_위촉기준재적사원월별리스트]
@점포코드		AS VARCHAR(10)
,@기준년월		AS VARCHAR(6)
AS
BEGIN
	
	SET NOCOUNT ON;

	/************************************************************************************************************************************************************************************
	  0.집계성 테이블
	*************************************************************************************************************************************************************************************/
	CREATE TABLE #TEMP_최종결과(
		점포코드				VARCHAR(10)
	,   본부					VARCHAR(10)
	,	본부명					VARCHAR(100)
	,	지사					VARCHAR(10)
	,	지사명					VARCHAR(100)
	,	지점					VARCHAR(10)
	,	지점명					VARCHAR(100)
	,   순서					BIGINT
	,	레벨					INT 

	,	사원코드				VARCHAR(10)
	,	사원명					VARCHAR(30)
	
	,	접수일자				VARCHAR(8)
	,	특별위촉여부			INT
	,	모경동여부				INT
	,	생보유자격여부			INT
	,	손보유자격여부			INT
	,	재적수					INT

	,	교보생명_코드			VARCHAR(20)
	,	교보생명_접수일			VARCHAR(8)

	,	동부생명_코드			VARCHAR(20)
	,	동부생명_접수일			VARCHAR(8)

	,	동양생명_코드			VARCHAR(20)
	,	동양생명_접수일			VARCHAR(8)

	,	흥국생명_코드			VARCHAR(20)
	,	흥국생명_접수일			VARCHAR(8)

	,	KDB생명_코드			VARCHAR(20)
	,	KDB생명_접수일			VARCHAR(8)

	,	미래에셋_코드			VARCHAR(20)
	,	미래에셋_접수일			VARCHAR(8)

	,	한화생명_코드			VARCHAR(20)
	,	한화생명_접수일			VARCHAR(8)

	,	삼성생명_코드			VARCHAR(20)
	,	삼성생명_접수일			VARCHAR(8)

	,	AIA생명_코드			VARCHAR(20)
	,	AIA생명_접수일			VARCHAR(8)

	,	알리안츠생명_코드		VARCHAR(20)
	,	알리안츠생명_접수일		VARCHAR(8)

	,	신한생명_코드			VARCHAR(20)
	,	신한생명_접수일			VARCHAR(8)

	,	메트라이프_코드			VARCHAR(20)
	,	메트라이프_접수일		VARCHAR(8)

	,	DGB생명_코드			VARCHAR(20)
	,	DGB생명_접수일			VARCHAR(8)

	,	라이나생명_코드			VARCHAR(20)
	,	라이나생명_접수일		VARCHAR(8)

	,	PAC생명_코드			VARCHAR(20)
	,	PCA생명_접수일			VARCHAR(8)
	
	,	농협생명_코드			VARCHAR(20)
	,	농협생명_접수일			VARCHAR(8)
	
	,	현대라이프_코드			VARCHAR(20)
	,	현대라이프_접수일		VARCHAR(8)
	
	,	ING생명_코드			VARCHAR(20)
	,	ING생명_접수일			VARCHAR(8)
	
	,	KB생명_코드				VARCHAR(20)
	,	KB생명_접수일			VARCHAR(8)

	,	처브라이프_코드			VARCHAR(20)
	,	처브라이프_접수일		VARCHAR(8)
	
	,	KB손보_코드				VARCHAR(20)
	,	KB손보_접수일			VARCHAR(8)
	
	,	동부화재_코드			VARCHAR(20)
	,	동부화재_접수일			VARCHAR(8)
	
	,	MG손보_코드				VARCHAR(20)
	,	MG손보_접수일			VARCHAR(8)

	,	AIG손보_코드			VARCHAR(20)
	,	AIG손보_접수일			VARCHAR(8)

	,	메리츠화재_코드			VARCHAR(20)
	,	메리츠화재_접수일		VARCHAR(8)

	,	한화손보_코드			VARCHAR(20)
	,	한화손보_접수일			VARCHAR(8)

	,	현대해상_코드			VARCHAR(20)
	,	현대해상_접수일			VARCHAR(8)

	,	흥국화재_코드			VARCHAR(20)
	,	흥국화재_접수일			VARCHAR(8)

	,	롯데손보_코드			VARCHAR(20)
	,	롯데손보_접수일			VARCHAR(8)

	,	삼성화재_코드			VARCHAR(20)
	,	삼성화재_접수일			VARCHAR(8)

--	,	재일화재_코드			VARCHAR(20)
--	,	재일화재_접수일			VARCHAR(8)

	,	농협손보_코드			VARCHAR(20)
	,	농협손보_접수일			VARCHAR(8)
	)

	/************************************************************************************************************************************************************************************
	  1.기본자료집계
	*************************************************************************************************************************************************************************************/
	SELECT	A.점포코드							
	,		HM.본부								
	,		HM.단축본부명						AS 본부명			
	,		HM.지사									
	,		HM.지사명								
	,		HM.지점									
	,		HM.지점명								
	,		1									AS 순서
	,		4									AS 레벨				
										
	,		A.사원코드							
	,		HM.사원명							
												
	,		ISNULL(A.접수일자,'')				AS 접수일자						
	,		ISNULL(A.특별위촉여부,0)			AS 특별위촉여부					
	,		ISNULL(A.모경동여부,0)				AS 모경동여부					
	,		ISNULL(A.생보유자격여부,0)			AS 생보유자격여부				
	,		ISNULL(A.손보유자격여부,0)			AS 손보유자격여부				
	,		ISNULL(A.재적수,0)					AS 재적수						
	
	,		ISNULL(A.교보생명_인원수,0)		AS 교보생명_인원수									
	,		ISNULL(A.교보생명_코드,'')			AS 교보생명_코드				
	,		ISNULL(A.교보생명_접수일,'')		AS 교보생명_접수일				
													
	,		ISNULL(A.동부생명_인원수,0)		AS 동부생명_인원수													
	,		ISNULL(A.동부생명_코드,'')			AS 동부생명_코드						
	,		ISNULL(A.동부생명_접수일,'')		AS 동부생명_접수일				
	
	,		ISNULL(A.동양생명_인원수,0)		AS 동양생명_인원수																			
	,		ISNULL(A.동양생명_코드,'')			AS 동양생명_코드					
	,		ISNULL(A.동양생명_접수일,'')		AS 동양생명_접수일
			
	,		ISNULL(A.흥국생명_인원수,0)		AS 흥국생명_인원수																		
	,		ISNULL(A.흥국생명_코드,'')			AS 흥국생명_코드					
	,		ISNULL(A.흥국생명_접수일,'')		AS 흥국생명_접수일				
	
	,		ISNULL(A.KDB생명_인원수,0)			AS KDB생명_인원수																				
	,		ISNULL(A.KDB생명_코드,'')			AS KDB생명_코드					
	,		ISNULL(A.KDB생명_접수일,'')			AS KDB생명_접수일				
	
	,		ISNULL(A.미래에셋_인원수,0)		AS 미래에셋_인원수																		
	,		ISNULL(A.미래에셋_코드,'')			AS 미래에셋_코드					
	,		ISNULL(A.미래에셋_접수일,'')		AS 미래에셋_접수일				
																
	,		ISNULL(A.한화생명_인원수,0)		AS 한화생명_인원수																			
	,		ISNULL(A.한화생명_코드,'')			AS 한화생명_코드					
	,		ISNULL(A.한화생명_접수일,'')		AS 한화생명_접수일				
	
	,		ISNULL(A.삼성생명_인원수,0)		AS 삼성생명_인원수																		
	,		ISNULL(A.삼성생명_코드,'')			AS 삼성생명_코드					
	,		ISNULL(A.삼성생명_접수일,'')		AS 삼성생명_접수일				
									
	,		ISNULL(A.AIA생명_인원수,0)			AS AIA생명_인원수									
	,		ISNULL(A.AIA생명_코드,'')			AS AIA생명_코드					
	,		ISNULL(A.AIA생명_접수일,'')			AS AIA생명_접수일				
	
	,		ISNULL(A.알리안츠생명_인원수,0)	AS 알리안츠생명_인원수																				
	,		ISNULL(A.알리안츠생명_코드,'')		AS 알리안츠생명_코드				
	,		ISNULL(A.알리안츠생명_접수일,'')	AS 알리안츠생명_접수일			
	
	,		ISNULL(A.신한생명_인원수,0)		AS 신한생명_인원수																		
	,		ISNULL(A.신한생명_코드,'')			AS 신한생명_코드					
	,		ISNULL(A.신한생명_접수일,'')		AS 신한생명_접수일				
	
	,		ISNULL(A.메트라이프_인원수,0)		AS 메트라이프_인원수																
	,		ISNULL(A.메트라이프_코드,'')		AS 메트라이프_코드				
	,		ISNULL(A.메트라이프_접수일,'')		AS 메트라이프_접수일				
	
	,		ISNULL(A.DGB생명_인원수,0)			AS DGB생명_인원수																	
	,		ISNULL(A.DGB생명_코드,'')			AS DGB생명_코드					
	,		ISNULL(A.DGB생명_접수일,'')			AS DGB생명_접수일				
	
	,		ISNULL(A.라이나생명_인원수,0)		AS 라이나생명_인원수																				
	,		ISNULL(A.라이나생명_코드,'')		AS 라이나생명_코드				
	,		ISNULL(A.라이나생명_접수일,'')		AS 라이나생명_접수일				
	
	,		ISNULL(A.PCA생명_인원수,0)			AS PCA생명_인원수																	
	,		ISNULL(A.PCA생명_코드,'')			AS PAC생명_코드					
	,		ISNULL(A.PCA생명_접수일,'')			AS PCA생명_접수일				
							
	,		ISNULL(A.농협생명_인원수,0)		AS 농협생명_인원수														
	,		ISNULL(A.농협생명_코드,'')			AS 농협생명_코드					
	,		ISNULL(A.농협생명_접수일,'')		AS 농협생명_접수일				
	
	,		ISNULL(A.현대라이프_인원수,0)		AS 현대라이프_인원수																			
	,		ISNULL(A.현대라이프_코드,'')		AS 현대라이프_코드				
	,		ISNULL(A.현대라이프_접수일,'')		AS 현대라이프_접수일				
	
	,		ISNULL(A.ING생명_인원수,0)			AS ING생명_인원수																		
	,		ISNULL(A.ING생명_코드,'')			AS ING생명_코드					
	,		ISNULL(A.ING생명_접수일,'')			AS ING생명_접수일				
	
	,		ISNULL(A.KB생명_인원수,0)			AS KB생명_인원수																					
	,		ISNULL(A.KB생명_코드,'')			AS KB생명_코드					
	,		ISNULL(A.KB생명_접수일,'')			AS KB생명_접수일	
	
	,		ISNULL(A.처브라이프_인원수,0)		AS 처브라이프_인원수	
	,		ISNULL(A.처브라이프_코드,'')		AS 처브라이프_코드					
	,		ISNULL(A.처브라이프_접수일,'')		AS 처브라이프_접수일					
	
	,		ISNULL(A.KB손보_인원수,0)			AS KB손보_인원수																				
	,		ISNULL(A.KB손보_코드,'')			AS KB손보_코드					
	,		ISNULL(A.KB손보_접수일,'')			AS KB손보_접수일					
	
	,		ISNULL(A.동부화재_인원수,0)		AS 동부화재_인원수																	
	,		ISNULL(A.동부화재_코드,'')			AS 동부화재_코드					
	,		ISNULL(A.동부화재_접수일,'')		AS 동부화재_접수일				
	
	,		ISNULL(A.MG손보_인원수,0)			AS MG손보_인원수																		
	,		ISNULL(A.MG손보_코드,'')			AS MG손보_코드					
	,		ISNULL(A.MG손보_접수일,'')			AS MG손보_접수일					
	
	,		ISNULL(A.AIG손보_인원수,0)			AS AIG손보_인원수																				
	,		ISNULL(A.AIG손보_코드,'')			AS AIG손보_코드					
	,		ISNULL(A.AIG손보_접수일,'')			AS AIG손보_접수일				
	
	,		ISNULL(A.메리츠화재_인원수,0)		AS 메리츠화재_인원수																			
	,		ISNULL(A.메리츠화재_코드,'')		AS 메리츠화재_코드				
	,		ISNULL(A.메리츠화재_접수일,'')		AS 메리츠화재_접수일				
	
	,		ISNULL(A.한화손보_인원수,0)		AS 한화손보_인원수																				
	,		ISNULL(A.한화손보_코드,'')			AS 한화손보_코드					
	,		ISNULL(A.한화손보_접수일,'')		AS 한화손보_접수일				
			
	,		ISNULL(A.현대해상_인원수,0)		AS 현대해상_인원수																	
	,		ISNULL(A.현대해상_코드,'')			AS 현대해상_코드					
	,		ISNULL(A.현대해상_접수일,'')		AS 현대해상_접수일				
	
	,		ISNULL(A.흥국화재_인원수,0)		AS 흥국화재_인원수																		
	,		ISNULL(A.흥국화재_코드,'')			AS 흥국화재_코드					
	,		ISNULL(A.흥국화재_접수일,'')		AS 흥국화재_접수일				
	
	,		ISNULL(A.롯데손보_인원수,0)		AS 롯데손보_인원수																				
	,		ISNULL(A.롯데손보_코드,'')			AS 롯데손보_코드					
	,		ISNULL(A.롯데손보_접수일,'')		AS 롯데손보_접수일				
	
	,		ISNULL(A.삼성화재_인원수,0)		AS 삼성화재_인원수																				
	,		ISNULL(A.삼성화재_코드,'')			AS 삼성화재_코드					
	,		ISNULL(A.삼성화재_접수일,'')		AS 삼성화재_접수일				
																			
	--,		A.재일화재_코드					AS 재일화재_코드					
	--,		A.재일화재_접수일				AS 재일화재_접수일				
	
	,		ISNULL(A.농협손보_인원수,0)		AS 농협손보_인원수																		
	,		ISNULL(A.농협손보_코드,'')			AS 농협손보_코드					
	,		ISNULL(A.농협손보_접수일,'')		AS 농협손보_접수일				

	into	#TEMP_기본자료
	FROM	사원_재적_위촉기준_월별집계						A
			LEFT OUTER JOIN 사원마스터_시점별V				HM WITH(NOLOCK)	  ON A.사원코드 = HM.사원코드 AND @기준년월 BETWEEN HM.시작년월 AND HM.종료년월
			--INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@기준년월)	B ON A.점포코드 = B.점포코드
	WHERE	A.기준년월 = @기준년월
	 

	/************************************************************************************************************************************************************************************
	  2.회사계
	*************************************************************************************************************************************************************************************/
 
	/************************************************************************************************************************************************************************************
	  3.본부계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT	A.본부										
	,		A.본부
	,		A.본부명	 
	,		''			 --A.지사
	,		''			 --A.지사명
	,		''			 --A.지점
	,		''			 --A.지점명
	,		1 순서
	,		1 레벨

	,		''	
	,		''

	,		''
	,		SUM(ISNULL(A.특별위촉여부,0))
	,		SUM(ISNULL(A.모경동여부,0))
	,		SUM(ISNULL(A.생보유자격여부,0))
	,		SUM(ISNULL(A.손보유자격여부,0))
	,		SUM(ISNULL(A.재적수,0))

	,		CONVERT(VARCHAR,ISNULL(SUM(교보생명_인원수),0)) 		
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(동부생명_인원수),0))				 	
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(동양생명_인원수),0))							
	,		''					

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KDB생명_인원수),0))	
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(미래에셋_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(한화생명_인원수),0))		
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성생명_인원수),0))			
	,		''			
	
	,		CONVERT(VARCHAR,ISNULL(SUM(AIA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(알리안츠생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(신한생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메트라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(DGB생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(라이나생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(PCA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(농협생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(현대라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(ING생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(처브라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(동부화재_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(MG손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(AIG손보_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메리츠화재_인원수),0))				
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(한화손보_인원수),0))					 	
	,		''												 
															 
	,		CONVERT(VARCHAR,ISNULL(SUM(현대해상_인원수),0))					 	
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국화재_인원수),0))					 
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(롯데손보_인원수),0))							
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성화재_인원수),0))					 
	,		''					 

	--,		''													-- A.재일화재_코드 
	--,		''													-- A.재일화재_접수일

	,		CONVERT(VARCHAR,ISNULL(SUM(농협손보_인원수),0))				 	
	,		''				 
	
	FROM	#TEMP_기본자료		A

	WHERE	A.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY A.본부, A.본부명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.본부 = B.점포코드 
	AND		A.순서 = 1
	
	/************************************************************************************************************************************************************************************
	  4.지사계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT	A.지사									
	,		A.본부
	,		A.본부명	 
	,		A.지사
	,		A.지사명
	,		''			 --A.지점
	,		''			 --A.지점명
	,		1 순서
	,		2 레벨

	,		''	
	,		''

	,		''
	,		SUM(ISNULL(A.특별위촉여부,0))
	,		SUM(ISNULL(A.모경동여부,0))
	,		SUM(ISNULL(A.생보유자격여부,0))
	,		SUM(ISNULL(A.손보유자격여부,0))
	,		SUM(ISNULL(A.재적수,0))

	,		CONVERT(VARCHAR,ISNULL(SUM(교보생명_인원수),0)) 		
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(동부생명_인원수),0))				 	
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(동양생명_인원수),0))							
	,		''					

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KDB생명_인원수),0))	
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(미래에셋_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(한화생명_인원수),0))		
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성생명_인원수),0))			
	,		''			
	
	,		CONVERT(VARCHAR,ISNULL(SUM(AIA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(알리안츠생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(신한생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메트라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(DGB생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(라이나생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(PCA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(농협생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(현대라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(ING생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(처브라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(동부화재_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(MG손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(AIG손보_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메리츠화재_인원수),0))				
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(한화손보_인원수),0))					 	
	,		''												 
															 
	,		CONVERT(VARCHAR,ISNULL(SUM(현대해상_인원수),0))					 	
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국화재_인원수),0))					 
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(롯데손보_인원수),0))							
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성화재_인원수),0))					 
	,		''					 

	--,		''													-- A.재일화재_코드 
	--,		''													-- A.재일화재_접수일

	,		CONVERT(VARCHAR,ISNULL(SUM(농협손보_인원수),0))				 	
	,		''				 

	FROM	#TEMP_기본자료		A

	WHERE	A.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		A.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY A.본부, A.본부명, A.지사, A.지사명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지사 = B.점포코드 
	AND		A.순서 = 1

	/************************************************************************************************************************************************************************************
	  5.지점계
	*************************************************************************************************************************************************************************************/
	INSERT INTO #TEMP_최종결과
	SELECT	A.지점									
	,		A.본부
	,		A.본부명	 
	,		A.지사
	,		A.지사명
	,		A.지점
	,		A.지점명
	,		1 순서
	,		3 레벨

	,		''	
	,		''

	,		''
	,		SUM(ISNULL(A.특별위촉여부,0))
	,		SUM(ISNULL(A.모경동여부,0))
	,		SUM(ISNULL(A.생보유자격여부,0))
	,		SUM(ISNULL(A.손보유자격여부,0))
	,		SUM(ISNULL(A.재적수,0))

	,		CONVERT(VARCHAR,ISNULL(SUM(교보생명_인원수),0)) 		
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(동부생명_인원수),0))				 	
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(동양생명_인원수),0))							
	,		''					

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KDB생명_인원수),0))	
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(미래에셋_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(한화생명_인원수),0))		
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성생명_인원수),0))			
	,		''			
	
	,		CONVERT(VARCHAR,ISNULL(SUM(AIA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(알리안츠생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(신한생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메트라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(DGB생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(라이나생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(PCA생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(농협생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(현대라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(ING생명_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB생명_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(처브라이프_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(KB손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(동부화재_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(MG손보_인원수),0))				
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(AIG손보_인원수),0))			
	,		''			

	,		CONVERT(VARCHAR,ISNULL(SUM(메리츠화재_인원수),0))				
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(한화손보_인원수),0))					 	
	,		''												 
															 
	,		CONVERT(VARCHAR,ISNULL(SUM(현대해상_인원수),0))					 	
	,		''					 

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국화재_인원수),0))					 
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(롯데손보_인원수),0))							
	,		''				 

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성화재_인원수),0))					 
	,		''					 

	--,		''													-- A.재일화재_코드 
	--,		''													-- A.재일화재_접수일

	,		CONVERT(VARCHAR,ISNULL(SUM(농협손보_인원수),0))				 	
	,		''				 
	
	FROM	#TEMP_기본자료		A


	WHERE	A.본부  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 본부 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		A.지사  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지사 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'
	AND		A.지점  LIKE CASE WHEN @점포코드 = '0000000001' THEN '' ELSE ( SELECT 지점 FROM 점포마스터 WHERE 점포코드 = @점포코드) END +'%'

	GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명
 
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지점 = B.점포코드 
	AND		A.순서 = 1
 
	/************************************************************************************************************************************************************************************
	 6.사원 집계
	*************************************************************************************************************************************************************************************/

	INSERT INTO #TEMP_최종결과
	SELECT 		점포코드			
	,			본부				
	,			본부명				
	,			지사				
	,			지사명				
	,			지점				
	,			지점명				
	,			순서				
	,			레벨				
	
	,			사원코드			
	,			사원명				
	
	,			접수일자			
	,			특별위촉여부		
	,			모경동여부			
	,			생보유자격여부		
	,			손보유자격여부		
	,			재적수				
	
	,			교보생명_코드		
	,			교보생명_접수일		
	
	,			동부생명_코드		
	,			동부생명_접수일		
	
	,			동양생명_코드		
	,			동양생명_접수일		
	
	,			흥국생명_코드		
	,			흥국생명_접수일		
	
	,			KDB생명_코드		
	,			KDB생명_접수일		
	
	,			미래에셋_코드		
	,			미래에셋_접수일		
	
	,			한화생명_코드		
	,			한화생명_접수일		
	
	,			삼성생명_코드		
	,			삼성생명_접수일		
	
	,			AIA생명_코드		
	,			AIA생명_접수일		
	
	,			알리안츠생명_코드	
	,			알리안츠생명_접수일	
	
	,			신한생명_코드		
	,			신한생명_접수일		
	
	,			메트라이프_코드		
	,			메트라이프_접수일	
	
	,			DGB생명_코드		
	,			DGB생명_접수일		
	
	,			라이나생명_코드		
	,			라이나생명_접수일	
	
	,			PAC생명_코드		
	,			PCA생명_접수일		
	
	,			농협생명_코드		
	,			농협생명_접수일		
	
	,			현대라이프_코드		
	,			현대라이프_접수일	
	
	,			ING생명_코드		
	,			ING생명_접수일		
	
	,			KB생명_코드			
	,			KB생명_접수일		
	
	,			처브라이프_코드		
	,			처브라이프_접수일	
	
	,			KB손보_코드			
	,			KB손보_접수일		
	
	,			동부화재_코드		
	,			동부화재_접수일		
	
	,			MG손보_코드			
	,			MG손보_접수일		
	
	,			AIG손보_코드		
	,			AIG손보_접수일		
	
	,			메리츠화재_코드		
	,			메리츠화재_접수일	
	
	,			한화손보_코드		
	,			한화손보_접수일		
	
	,			현대해상_코드		
	,			현대해상_접수일		
	
	,			흥국화재_코드		
	,			흥국화재_접수일		
	
	,			롯데손보_코드		
	,			롯데손보_접수일		
	
	,			삼성화재_코드		
	,			삼성화재_접수일		
	
	--,			재일화재_코드		
	--,			재일화재_접수일		
	
	,			농협손보_코드		
	,			농협손보_접수일		
	
	FROM		#TEMP_기본자료


	
	-- 순서값 셋팅
	UPDATE	A
	SET		A.순서 = B.순서3 
	FROM	#TEMP_최종결과 A, 점포마스터 B
	WHERE	A.지점 = B.점포코드 
	AND		A.순서 = 1 AND A.레벨 = 4

	/************************************************************************************************************************************************************************************
	 7.최종 결과
	*************************************************************************************************************************************************************************************/
	
	SELECT	@기준년월							AS 기준년월							
	,		'0000000001'						AS 점포코드							
	,		'0000000001'						AS 본부				
	,		'회사계'							AS 본부명				
	,		''									AS 지사				
	,		''									AS 지사명				
	,		''									AS 지점				
	,		''									AS 지점명				
	,		0									AS 순서												
	,		0									AS 레벨												

	,		''									AS 사원코드			
	,		''									AS 사원명				
													
	,		''									AS	접수일자			
	,		SUM(ISNULL(A.특별위촉여부,0))		AS	특별위촉여부		
	,		SUM(ISNULL(A.모경동여부,0))			AS	모경동여부			
	,		SUM(ISNULL(A.생보유자격여부,0))		AS	생보유자격여부		
	,		SUM(ISNULL(A.손보유자격여부,0))		AS	손보유자격여부		
	,		SUM(ISNULL(A.재적수,0))				AS	재적수				
											 
	,		CONVERT(VARCHAR,ISNULL(SUM(교보생명_인원수),0)) 				교보생명_코드		
	,		''					 											교보생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(동부생명_인원수),0))				 	동부생명_코드		
	,		''				 												동부생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(동양생명_인원수),0))					동양생명_코드				
	,		''																동양생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국생명_인원수),0))					흥국생명_코드		
	,		''																흥국생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(KDB생명_인원수),0))					KDB생명_코드		
	,		''																KDB생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(미래에셋_인원수),0))					미래에셋_코드		
	,		''																미래에셋_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(한화생명_인원수),0))					한화생명_코드		
	,		''																한화생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성생명_인원수),0))					삼성생명_코드		
	,		''																삼성생명_접수일		
	
	,		CONVERT(VARCHAR,ISNULL(SUM(AIA생명_인원수),0))					AIA생명_코드		
	,		''																AIA생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(알리안츠생명_인원수),0))				알리안츠생명_코드	
	,		''																알리안츠생명_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(신한생명_인원수),0))					신한생명_코드		
	,		''																신한생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(메트라이프_인원수),0))				메트라이프_코드		
	,		''																메트라이프_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(DGB생명_인원수),0))					DGB생명_코드		
	,		''																DGB생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(라이나생명_인원수),0))				라이나생명_코드		
	,		''																라이나생명_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(PCA생명_인원수),0))					PAC생명_코드		
	,		''																PCA생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(농협생명_인원수),0))					농협생명_코드		
	,		''																농협생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(현대라이프_인원수),0))				현대라이프_코드		
	,		''																현대라이프_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(ING생명_인원수),0))					ING생명_코드		
	,		''																ING생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(KB생명_인원수),0))					KB생명_코드			
	,		''																KB생명_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(처브라이프_인원수),0))				처브라이프_코드		
	,		''																처브라이프_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(KB손보_인원수),0))					KB손보_코드			
	,		''																KB손보_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(동부화재_인원수),0))					동부화재_코드		
	,		''																동부화재_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(MG손보_인원수),0))					MG손보_코드			
	,		''																MG손보_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(AIG손보_인원수),0))					AIG손보_코드		
	,		''																AIG손보_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(메리츠화재_인원수),0))				메리츠화재_코드		
	,		''					 											메리츠화재_접수일	

	,		CONVERT(VARCHAR,ISNULL(SUM(한화손보_인원수),0))					한화손보_코드		 	
	,		''												 				한화손보_접수일		
															 
	,		CONVERT(VARCHAR,ISNULL(SUM(현대해상_인원수),0))					현대해상_코드		 	
	,		''					 											현대해상_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(흥국화재_인원수),0))					흥국화재_코드		 
	,		''				 												흥국화재_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(롯데손보_인원수),0))					롯데손보_코드				
	,		''				 												롯데손보_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(삼성화재_인원수),0))					삼성화재_코드		 
	,		''					 											삼성화재_접수일		

	--,		''																재일화재_코드		
	--,		''																재일화재_접수일		

	,		CONVERT(VARCHAR,ISNULL(SUM(농협손보_인원수),0))				 	농협손보_코드		
	,		''				 												농협손보_접수일		
														
	FROM	#TEMP_기본자료		A			
	
	union all

	SELECT @기준년월 AS 기준년월 ,* 
	FROM #TEMP_최종결과
	ORDER BY 순서, 레벨

	-- exec P_JoinEmpMonthList_위촉기준재적사원월별리스트 '0000000001','201611'



END

