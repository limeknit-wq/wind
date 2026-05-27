CREATE VIEW dbo.사원_수수료계산요소v
AS
SELECT  a.일련번호, a.사원코드, a.구분코드, b.NM_CODE AS 구분명, (CASE WHEN a.구분코드 = '02' THEN c.NM_CODE ELSE a.Fact1 END) AS Fact1, a.Fact2, a.Fact3, a.Fact4, a.Fact5, 
               a.Fact1 AS Fact1_code, a.순서, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자
FROM     dbo.사원_수수료계산요소 AS a INNER JOIN
               dbo.SY_HRCODE AS b ON a.구분코드 = b.CD_CODE AND b.CL_CODE = 'HU241' LEFT OUTER JOIN
               dbo.SY_HRCODE AS c ON a.Fact1 = c.CD_CODE AND c.CL_CODE = 'HU245'
