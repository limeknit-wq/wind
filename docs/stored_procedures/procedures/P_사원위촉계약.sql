
CREATE proc [dbo].[P_사원위촉계약]
  @사원코드1  varchar(10) = '',
  @사원코드2  varchar(10) = '',
  @사원코드3  varchar(10) = ''
  as
  set nocount on 

 begin
 SELECT 
	x.사원코드,
	b.사원명,
	x.접수일자,
	x.등록사원코드,
	c.사원명 등록사원명,
	x.등록일자,
	x.수정사원코드,
	d.사원명 수정사원명,
	x.수정일자
FROM
	사원마스터 b,
	사원_위촉계약서접수이력 x,
	(
	SELECT
		bb.사원코드,
		bb.사원명
	FROM
		사원_위촉계약서접수이력 xx,
		사원마스터 bb
	WHERE
		xx.사원코드=@사원코드1
		and xx.등록사원코드=bb.사원코드) c,
	(
	SELECT
		bb.사원코드,
		bb.사원명
	FROM
		사원_위촉계약서접수이력 xx,
		사원마스터 bb
	WHERE
		xx.사원코드=@사원코드2
		and xx.수정사원코드=bb.사원코드) d
WHERE
	x.사원코드=@사원코드3
	and x.사원코드 = b.사원코드
	and x.등록사원코드 = c.사원코드
	and x.수정사원코드 = d.사원코드


end
