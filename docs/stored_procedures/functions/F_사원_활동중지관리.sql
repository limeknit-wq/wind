-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

CREATE FUNCTION  [dbo].[F_사원_활동중지관리]
/*========================================================*/
-- 작성일	:	2019.01.24
-- 작성자	:	IC,Kim 
-- 설명		:	사원_활동중지관리를 활동중지해제일자 기준으로, 정지(01)중인지, 해제(02) 인지 찾을수 있게 
--              테이블함수로 작성 
-- 변경이력	:	 
-- SELECT U.* FROM  DBO.F_사원_활동중지관리('201901') U where 활동상태구분 = '02'
 
/*========================================================*/
(	
 @기준년월				AS	VARCHAR(6) 
)

RETURNS TABLE
AS
 
	RETURN

	  select * ,
	         case when left(활동중지해제일자,6) > @기준년월 then '01' else '02' end as 활동상태구분
	    from 사원_활동중지관리 
