/* 손보_제3보험 */
CREATE VIEW dbo.사원_보수교육이력v
AS
SELECT  a.사원코드, a.보수교육구분, a.보수교육년월, a.보수교육시작일, a.보수교육종료일, a.보수교육종류, a.보수교육수료일, a.보수교육이수여부, a.CI번호, a.말소여부, 
               a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자, b.사원명, b.직상점포코드, b.사업단, b.사업단명, b.본부, b.본부명, b.지점, b.지점명, b.센터, b.센터명, b.팀, b.팀명, 
               c.NM_CODE AS 보수교육구분명, d.NM_CODE AS 보수교육종류명, b.협회고유번호, H01.협회등록일자 AS 생보_협회등록일자, H02.협회등록일자 AS 손보_협회등록일자, 
               H03.협회등록일자 AS 생보_제3보험_협회등록일자, H04.협회등록일자 AS 손보_제3보험_협회등록일자, CASE WHEN isdate(a.보수교육수료일) 
               = 1 THEN 'Y' ELSE 'N' END AS 수료여부
FROM     dbo.사원_보수교육이력 AS a INNER JOIN
               dbo.사원마스터V AS b ON a.사원코드 = b.사원코드 AND b.재직구분 = '001' AND b.재직상세 IN ('101', '102', '103', '104') LEFT OUTER JOIN
               dbo.SY_HRCODE AS c ON a.보수교육구분 = c.CD_CODE AND c.CL_CODE = 'HU98' LEFT OUTER JOIN
               dbo.SY_HRCODE AS d ON a.보수교육종류 = d.CD_CODE AND d.CL_CODE = 'HU226' LEFT OUTER JOIN
               dbo.사원_생손보협회등록말소이력 AS H01 ON a.사원코드 = H01.사원코드 AND H01.협회구분 = 'H01' LEFT OUTER JOIN
               dbo.사원_생손보협회등록말소이력 AS H02 ON a.사원코드 = H02.사원코드 AND H02.협회구분 = 'H02' LEFT OUTER JOIN
               dbo.사원_생손보협회등록말소이력 AS H03 ON a.사원코드 = H03.사원코드 AND H03.협회구분 = 'H03' LEFT OUTER JOIN
               dbo.사원_생손보협회등록말소이력 AS H04 ON a.사원코드 = H04.사원코드 AND H04.협회구분 = 'H04'
