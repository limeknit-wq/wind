
-- 신전산 MegaNet 반영 완료
/*
	 select '@'+b.name+' '+case b.xtype when 167 then 'varchar('+convert(varchar(5),b.length)+') = '''','
	                                    when 108 then 'numeric('+convert(varchar(5),b.xprec)+','+convert(varchar(5),b.xscale)+')=0,' end
	   from sysobjects a, syscolumns b
	  where a.name = '수수료조직_리치'
	    and a.id = b.id

	 select '@'+b.name+','
	   from sysobjects a, syscolumns b
	  where a.name = '수수료조직_리치'
	    and a.id = b.id


     select * delete from 수수료조직_리치 where 사원코드 = ''
	 --EXEC sp_tablespec 수수료조직_메가에프 
*/
CREATE PROCEDURE [dbo].[P_수수료조직_메가에프](
	@구분		VARCHAR(1) = 'I',
	@마감월     varchar(6)  = '',
	@사원코드	varchar(20) = '',
	@시작일자	varchar(10) = '',
	@종료일자	varchar(10) = '',
	@생보관리자코드1 varchar(20) = '',
	@생보관리자코드2 varchar(20) = '',
	@생보관리자코드3 varchar(20) = '',
	@생보관리자코드4 varchar(20) = '',
	@생보관리자코드5 varchar(20) = '',
	@생보관리자코드6 varchar(20) = '',
	@생보관리자코드7 varchar(20) = '',
	@손보관리자코드1 varchar(20) = '',
	@손보관리자코드2 varchar(20) = '',
	@손보관리자코드3 varchar(20) = '',
	@손보관리자코드4 varchar(20) = '',
	@손보관리자코드5 varchar(20) = '',
	@손보관리자코드6 varchar(20) = '',
	@손보관리자코드7 varchar(20) = '',
	@비고			 varchar(100)= '',
    @등록사원코드    VARCHAR(15) = ''

)	
AS
BEGIN
	SET NOCOUNT ON;

	IF @구분 = 'D'
	BEGIN
	
		DELETE x FROM 수수료조직_메가에프 AS x WHERE x.마감월 =  left(@마감월,6)

	END -- end of IF : D

	IF @구분 = 'I'
	BEGIN

        if @사원코드 <> ''
		INSERT INTO 수수료조직_메가에프
		           ( 마감월,사원코드,시작일자,종료일자,
					 생보관리자코드1,생보관리자코드2,생보관리자코드3,생보관리자코드4,생보관리자코드5,생보관리자코드6,생보관리자코드7,
					 손보관리자코드1,손보관리자코드2,손보관리자코드3,손보관리자코드4,손보관리자코드5,손보관리자코드6,손보관리자코드7,
					 비고,등록사원코드,등록일자,수정일자 )
		VALUES(left(@마감월,6),@사원코드,@시작일자,@종료일자,
				@생보관리자코드1,@생보관리자코드2,@생보관리자코드3,@생보관리자코드4,@생보관리자코드5,@생보관리자코드6,@생보관리자코드7,
				@손보관리자코드1,@손보관리자코드2,@손보관리자코드3,@손보관리자코드4,@손보관리자코드5,@손보관리자코드6,@손보관리자코드7,
				@비고,@등록사원코드,getdate(),getdate())

	END -- end of IF : I

END
