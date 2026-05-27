

CREATE VIEW [dbo].[수수료환수규정2V]
AS

SELECT	A.본부, ISNULL(B.점포명,'') 본부명,  A.지사, ISNULL(C.점포명,'') 지사명, A.지점, ISNULL(D.점포명,'') 지점명, 
		A.보험사코드, ISNULL(E.NM_CODE,'') 보험사명, case when ISNULL(E.STR_RELATION2,'') = 'L' THEN '생보'
														  when ISNULL(E.STR_RELATION2,'') = 'N' THEN '손보'
														  ELSE ''
													 END AS 보험사구분, 
		A.상품구분, A.상품상세구분,  A.시작일자, A.종료일자, A.지급구분, A.SEQ, 
		A.환수율2, A.환수율3, A.환수율4, A.환수율5, A.환수율6, A.환수율7, A.환수율8, A.환수율9, A.환수율10, A.환수율11, A.환수율12, A.환수율13, A.환수율14, 
		A.환수율15, A.환수율16, A.환수율17, A.환수율18, A.환수율19, A.환수율20, A.환수율21, A.환수율22, A.환수율23, A.환수율24, A.비고, A.종료구분, 
		A.등록자, A.시스템일자
FROM	수수료환수규정2 A(NOLOCK)
LEFT OUTER JOIN
		점포마스터 B
ON		A.본부 = B.점포코드
LEFT OUTER JOIN
		점포마스터 C
ON		A.지사 = C.점포코드
LEFT OUTER JOIN
		점포마스터 D
ON		A.지점 = D.점포코드
LEFT OUTER JOIN   
		SY_HRCODE E
ON		A.보험사코드 = E.CD_CODE 
AND		E.CL_CODE = 'IS01'

