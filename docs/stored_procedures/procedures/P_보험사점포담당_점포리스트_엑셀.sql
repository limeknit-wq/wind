 

create PROC [dbo].[P_보험사점포담당_점포리스트_엑셀]
/*========================================================*/
-- 작성일   :   2016.07.27
-- 작성자   :   IC,Kim
-- 설명     :   보험사점포별담당자의 엑셀 다운로드용 자료..셋팅
-- 변경이력 :
-- EXEC [P_점포현황] '', '', '', '서울'
/*========================================================*/
 @점포코드          AS  NVARCHAR(10) 
AS


-- P_SocietyRegistedBranchList_점포현황 '0000000009','','','','201706',''

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;
-- 대칭키 오픈 후 암호화 저장방법 및 복호화 방법
--OPEN SYMMETRIC KEY SSN_Key
--DECRYPTION BY CERTIFICATE JuminNum;

    --
  IF ISNULL(@점포코드,'')='' SET @점포코드 ='0000000001'

    SELECT  --CASE WHEN B.NM_CODE = '본부'
            --THEN '본사' ELSE B.NM_CODE END								AS 지역
            case when A.점포코드 ='0000000001' then '본사' else  replace(FA.본부명,'본부','') end as 본부명
    ,       A.지사  
    ,       A.지사명  
	,       A.지점 
	,       A.지점명
	,       A.지점명 as 점포명
	,       A.지점 as 점포코드
	 
    /*,       CASE WHEN ISNULL(G.임차여부, 'F') = 'T'
            THEN ISNULL(H.NM_CODE, '')
            ELSE ''
            END															AS 임차여부
			*/
    FROM    점포마스터V					A
			LEFT JOIN SY_HRCODE         B   ON  B.CL_CODE = 'IS20' AND A.지역코드 = B.CD_CODE 
            INNER JOIN F_ORG_TopDown_현시점(@점포코드) FA ON A.점포코드 = FA.점포코드  and FA.조직구분코드 ='05'
    WHERE   1 = 1
    --AND       A.YN_USE = 'T'
    AND     A.사용여부 = 'T'
	--and     A.점포영업유무 ='T'
	and     A.점포분류= '05'  
	 
    ORDER BY A.순서3
    ;
END
  