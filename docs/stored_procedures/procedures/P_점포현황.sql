


CREATE PROC [dbo].[P_점포현황]
/*========================================================*/
-- 작성일   :   2016.05.17
-- 작성자   :   
-- 설명     :   점포현황 조회
-- 변경이력 :
-- EXEC [P_점포현황] '', '', '', '서울'
/*========================================================*/
 @점포코드          AS  NVARCHAR(10)
,@직할여부          AS  NVARCHAR(10)    --본점만 OR 지점만 OR 전체
,@주소              AS  NVARCHAR(100)
,@지역				AS  NVARCHAR(3)
AS

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;

    --

    SELECT  CASE WHEN B.NM_CODE = '본부'
            THEN '본사' ELSE B.NM_CODE END								AS 지역

    ,       A.점포코드
    ,       A.점포명

    ,       A.협회등록지점장명
    ,       A.휴대폰
    ,       A.전화번호
    ,       A.팩스번호

    ,       A.우편번호
    ,       A.주소

    ,       A.협회신고일

    ,       A.협회지점번호
    ,       A.사용인감번호

    ,       HU.생보유자격여부											AS 생보유자격여부
    ,       HU.손보유자격여부											AS 손보유자격여부

    ,       CASE WHEN ISNULL(G.임차여부, 'F') = 'T'
            THEN ISNULL(H.NM_CODE, '')
            ELSE ''
            END															AS 임차여부

    FROM    점포마스터					A
			LEFT JOIN SY_HRCODE         B   ON  B.CL_CODE = 'IS20' AND A.지역코드 = B.CD_CODE
            LEFT OUTER JOIN (--임차정보
                            SELECT  점포코드
                            ,       MAX(보험사코드)    AS 보험사코드
                            ,       'T'                AS 임차여부
                            ,       MAX(임차상태)      AS 임차상태
                            FROM    점포_임차정보
                            WHERE   임차상태 = 'A'
                            GROUP BY 점포코드
                            )           G   ON  A.점포코드 = G.점포코드
            LEFT OUTER JOIN SY_HRCODE   H   ON  H.CL_CODE = 'IS01' AND G.보험사코드 = H.CD_CODE
            LEFT OUTER JOIN (
                            --점포별유실적
                            SELECT  HU.점포코드
                            ,       SUM(CASE WHEN HD.생보유자격여부 = 'T' THEN 1 ELSE 0 END)    AS 생보유자격여부
                            ,       SUM(CASE WHEN HD.손보유자격여부 = 'T' THEN 1 ELSE 0 END)    AS 손보유자격여부
                            FROM    사원마스터                   HU
                                    LEFT OUTER JOIN 사원_상세1  HD  ON  HU.사원코드 = HD.사원코드
                            WHERE   ISNULL(HU.퇴직여부, 'F') = 'F'
                            GROUP BY HU.점포코드

                            UNION ALL
                            --회사전체 유실적
                            SELECT  '0000000001'   점포코드
                            ,       SUM(CASE WHEN HD.생보유자격여부 = 'T' THEN 1 ELSE 0 END)    AS 생보유자격여부
                            ,       SUM(CASE WHEN HD.손보유자격여부 = 'T' THEN 1 ELSE 0 END)    AS 손보유자격여부
                            FROM    사원마스터                   HU
                                    LEFT OUTER JOIN 사원_상세1  HD  ON  HU.사원코드 = HD.사원코드
                            WHERE   ISNULL(HU.퇴직여부, 'F') = 'F'
                            )           HU  ON  A.점포코드 = HU.점포코드
    WHERE   1 = 1
    --AND       A.YN_USE = 'T'
    AND     A.점포영업유무 = 'T'
    AND     A.점포코드 NOT IN ('0000000010', '0000000271', '0000000920', '0000000916', '0000000915', '0000000896', '0000000897') --'AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
    --협회등록된
    AND     ISDATE(A.협회신고일) = 1
    AND     ISNULL(A.협회폐쇄일, '') = ''

    -- 본사여부
    AND		(len(@직할여부)=0 OR A.직할여부 = @직할여부)

    -- 점포코드
	AND		(len(@점포코드)=0 OR A.점포코드 = @점포코드)


    -- 소재지지역코드_IS481
    AND     A.주소 LIKE @지역+'%'

    AND     A.주소 LIKE '%'+@주소+'%'

    ORDER BY A.순서1
    ;
END




