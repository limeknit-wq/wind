CREATE proc [dbo].[P_출석관리_업데이트]
	@사원번호 varchar(10) = '',
	@출석일자 varchar(8) = '',
	@관리자   varchar(10) = '',
	@MOD      varchar(1) = ''
as
IF (@MOD = 'I') BEGIN
	--IF not exists ( select 1 from SY_출석관리 where 사원번호 = @사원번호 and 출석일자 = @출석일자 ) BEGIN
		INSERT INTO SY_출석관리 (사원번호, 출석일자, 관리자) VALUES (@사원번호, @출석일자, @관리자)
	--END
END
IF (@MOD = 'D') BEGIN
	DELETE SY_출석관리 WHERE 사원번호=@사원번호 AND 출석일자=@출석일자
END
