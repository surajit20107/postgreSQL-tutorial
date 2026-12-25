-- Creates a new database named youtube
-- CREATE DATABASE youtube;

-- Create a table
CREATE TABLE tech_youtubers (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100),
  channel VARCHAR(100),
  tech VARCHAR(50),
  subscribers_millions NUMERIC(4, 2),
  active BOOLEAN DEFAULT TRUE 
);

-- Insert data to the table
INSERT INTO tech_youtubers (name, channel, tech, subscribers_millions) VALUES
('CyberMentor', 'CyberMentor', 'Penetration Testing', 1.80),
('Null Byte', 'Null Byte', 'Ethical Hacking', 1.20),
('John Hammond', 'John Hammond', 'Cybersecurity', 1.50),
('LiveOverflow', 'LiveOverflow', 'Binary Exploitation', 0.60),
('IppSec', 'IppSec', 'CTF & Hacking', 0.45),
('STÖK', 'STÖK', 'Bug Bounty', 0.30),
('Hak5', 'Hak5', 'Hardware Hacking', 0.95),
('Off By One Security', 'Off By One Security', 'AppSec', 0.12),
('David Bombal', 'David Bombal', 'Linux & DevOps', 2.60);

-- Fetch the data
SELECT * FROM tech_youtubers;


------------------------- User Defined Functions (UDF) -------------------------

-- User Defined Functions (UDF)
CREATE FUNCTION total_youtubers()
RETURNS INTEGER
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN(SELECT COUNT(*) FROM tech_youtubers);
END;
$$;

-- Calling the function
SELECT * FROM total_youtubers();



-- Create get_youtubers_by_tech function
CREATE FUNCTION get_youtubers_by_tech(p_tech VARCHAR)
RETURNS TABLE(youtuber_name VARCHAR, youtuber_channel VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
  RETURN QUERY
  SELECT name, channel
  FROM tech_youtubers
  WHERE tech = p_tech;
END;
$$;

-- Call the get_youtubers_by_tech function
SELECT * FROM get_youtubers_by_tech('Cybersecurity');

-- Delete the function from database
DROP FUNCTION get_youtubers_by_tech(VARCHAR);



-- Create fuction to check channel category
-- If the function is already exists then update
CREATE OR REPLACE FUNCTION channel_category(subscribers_count NUMERIC)
RETURNS VARCHAR
LANGUAGE plpgsql
AS $$
BEGIN
  IF subscribers_count >= 1 THEN
    RETURN 'Big channel';
  ELSE
    RETURN 'Growing Channel';
  END IF;
END;
$$;

-- Invoke the function
SELECT name, channel_category(subscribers_millions) FROM tech_youtubers;


------------------------- STORED PROCEDURES -------------------------


-- Create PROCEDURE add_youtuber
CREATE PROCEDURE add_youtuber (
  youtuber_name VARCHAR,
  channel_name VARCHAR,
  tech_stack VARCHAR,
  total_subscribers NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
  INSERT INTO tech_youtubers (name, channel, tech, subscribers_millions)
  VALUES (youtuber_name, channel_name, tech_stack, total_subscribers);
END;
$$;

-- Call add_youtuber PROCEDURE
CALL add_youtuber('NetworkChuck', 'NetworkChuck', 'Networking', 3.40);

-- Remove add_youtuber PROCEDURE
DROP PROCEDURE add_youtuber(VARCHAR, VARCHAR, VARCHAR, NUMERIC);


-- Create deactivate_youtuber PROCEDURE
CREATE PROCEDURE deactivate_youtuber(channel_name VARCHAR)
LANGUAGE plpgsql
AS $$
BEGIN
  UPDATE tech_youtubers
  SET active = FALSE
  WHERE channel = channel_name;
END;
$$;

-- Call deactivate_youtuber PROCEDURE
CALL deactivate_youtuber('Null Byte');


SELECT * FROM tech_youtubers;
