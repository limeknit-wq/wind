CREATE VIEW dbo.상품보종마스터V
AS
SELECT  a.보험사코드, a.상품명, a.상품코드, a.보종코드, b.NM_CODE AS 보종코드명, b.STR_RELATION6 AS 생손보구분, b.STR_RELATION1 AS 계약구분, b.STR_RELATION5 AS 상품종류, 
               b.STR_RELATION2 AS 상품대분류, b.STR_RELATION3 AS 상품중분류, b.STR_RELATION4 AS 상품소분류, a.등록사원코드, a.등록일자, a.수정사원코드, a.수정일자, 
               a.보험사상품코드
FROM     dbo.상품보종마스터 AS a LEFT OUTER JOIN
               dbo.SY_HRCODE AS b ON a.보종코드 = b.CD_CODE AND b.CL_CODE = 'IS22'
