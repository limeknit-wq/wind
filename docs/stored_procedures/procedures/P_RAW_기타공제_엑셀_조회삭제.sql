
/******************************************************
-- 작성일	:	2019.05.03
-- 작성자	:	B.S.H
-- 설명		:	엑셀 업로드 화면 

-- 변경이력	: 
-- 참고사항	: 
     1.TABLE : RAW_기타공제_엑셀
	 2.엑셀업로드 : 기존 자료 삭제후 저장(UPDATE 없음)

	 3.구분명 : SELECT * FROM SY_HRCODE WHERE CL_CODE = 'IS330'

-- Drop Proc P_RAW_기타공제_엑셀_조회삭제

-- EXEC P_RAW_기타공제_엑셀_조회삭제 'S','201901','','ADMIN'
*******************************************************/
CREATE PROCEDURE [dbo].[P_RAW_기타공제_엑셀_조회삭제]
  @MOD		      AS VARCHAR(2)  = ''   --S:조회, D:삭제
 ,@지급년월	      AS VARCHAR(6)  = '' 
 ,@사원코드	      AS VARCHAR(10) = ''
 ,@등록사원코드	  AS VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	--1.삭제시
	IF @MOD = 'D'
	BEGIN
		 DELETE FROM RAW_기타공제_엑셀 WHERE 지급년월 = @지급년월;
		 DELETE FROM Pay_지급수수료_예외처리_지급공제 WHERE 지급년월 = @지급년월 AND 구분코드 = '10001'; --10001(기타공제)
	END
	
	--2.조회시
	ELSE IF @MOD = 'S'
	BEGIN
		 SELECT A.지급년월
		       ,A.사원코드,B.사원명

               ,A.이행보증보험료공제, A.지원보증보험료공제, A.신원보증보험료공제, A.SCC, A.손보_응시등록수수료, A.미환수상환액, A.정착지원수수료회입
               ,A.시책물품회입, A.민영보험공제, A.APP보험료공제, A.MDRT등록비공제, A.연말정산공제, A.산재보험공제,A. FP컨퍼런스, A.채권압류금액공제, A.한국기업데이터, A.학자금상환, A.VIP_세미나
               
			   ,A.등록자,C.사원명 AS 등록자명
               ,A.등록일자
		   FROM RAW_기타공제_엑셀 A (NOLOCK)
		        INNER JOIN 사원마스터 B (NOLOCK) ON A.사원코드 = B.사원코드
				LEFT OUTER JOIN 사원마스터 C (NOLOCK) ON A.등록자 = C.사원코드
		  WHERE A.지급년월 = @지급년월
		    AND   (CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
			    = (CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드  END)
          ORDER BY A.사원코드
		  ;
	END
   
END








