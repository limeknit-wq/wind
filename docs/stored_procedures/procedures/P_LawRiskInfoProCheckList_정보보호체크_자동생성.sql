-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.14
-- Description:	준법.리스크관리.정보보호 체크리스트 - 자동생성
-- =============================================
CREATE PROCEDURE [dbo].[P_LawRiskInfoProCheckList_정보보호체크_자동생성]
@년도			AS  NVARCHAR(4)
, @분기			AS  NVARCHAR(1)
, @점포코드		AS  NVARCHAR(10)
  
, @등록수정사원 AS  NVARCHAR(10)
AS

BEGIN

	SET NOCOUNT ON;
	BEGIN
        -- 준법리스크정보보호 체크 결과 : 기등록건 삭제
        DELETE  A
		FROM	리스크_정보보호체크결과 A INNER JOIN F_ORG_TopDown(@점포코드) B ON A.소속지점코드 = B.점포코드
        WHERE	A.년도 = @년도
        AND     A.분기 = @분기
     --   AND     소속지점코드 = @점포코드
        ;

        -- 준법리스크정보보호 체크 결과 : 생성
        INSERT INTO 리스크_정보보호체크결과
        (
            년도
        ,   분기
        ,   소속지점코드
        ,   문항번호
        ,   문항구분1
        ,   문항구분2
        ,   점검사항문장
        ,   점검결과
        ,   비고

        ,   등록사원코드  
        ,   등록일자      
        ,   수정사원코드  
        ,   수정일자      
        )
        SELECT  @년도
        ,       @분기
        ,       AA.점포코드

        ,       T1.문항번호       
        ,       T1.문항구분1
        ,       T1.문항구분2
        ,       T1.점검사항문장
        ,       T1.점검결과
        ,       T1.비고

        ,       @등록수정사원     
        ,       GETDATE()         
        ,       @등록수정사원     
        ,       GETDATE()         

        FROM   리스크_정보보호체크문장  T1
                LEFT OUTER JOIN         (
                                        SELECT  CM.점포코드
												, CM.점포명
                                        FROM    점포마스터					CM
										INNER JOIN F_ORG_TopDown(@점포코드) CD ON CM.점포코드 = CD.점포코드
                                        WHERE   CM.사용여부				= 'T'
                                        AND     CM.점포영업유무			= 'T'
                                        AND		CM.점포코드				NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
                                        AND     ISDATE(CM.협회신고일)		= 1
                                        AND     ISNULL(CM.협회폐쇄일, '')	= ''
                                        ) AA  ON 1=1
        --WHERE   AA.점포코드 = @점포코드
        ;
    END

    BEGIN
        -- 준법리스크정보보호 체크 담당자 : 기등록건 삭제
        DELETE	A
        FROM    리스크_정보보호담당자  A INNER JOIN F_ORG_TopDown(@점포코드) B ON A.소속지점코드 = B.점포코드
        WHERE   A.년도 = @년도
        AND     A.분기 = @분기
      --  AND     소속지점코드 = @점포코드
        ;

        -- 준법리스크정보보호 체크 담당자 : 생성
        INSERT INTO 리스크_정보보호담당자
        (
            년도
        ,   분기
        ,   소속지점코드

        ,   책임자사원코드
        ,   책임자사원명
        ,   책임자직책

        ,   등록사원코드
        ,   등록일자
        ,   수정사원코드
        ,   수정일자
        )
        SELECT  @년도
        ,       @분기
        ,       HP.지점

        ,       HP.사원코드
        ,       HP.사원명
        ,       HP.직책코드

        ,       @등록수정사원       
        ,       GETDATE()           
        ,       @등록수정사원       
        ,       GETDATE()           
        FROM    사원마스터                   HP
		INNER JOIN F_ORG_TopDown(@점포코드)  CD	ON HP.지점 = CD.점포코드
                
        WHERE   HP.지점  IN  (
                                SELECT  소속지점코드
                                FROM    리스크_정보보호체크결과
                                WHERE   1=1
                                AND     년도 =  @년도
                                AND     분기 =  @분기
                                )

        AND     ISNULL( HP.퇴직일자, '' ) = ''

        AND     (CASE WHEN HP.직책코드 IN ( 'B00', 'C00', 'E00' ) THEN '1' ELSE '0' END) = '1'

       -- AND     HP.지점 = @점포코드
        ;
    END
    
END

