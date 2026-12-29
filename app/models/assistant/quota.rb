module Assistant
  # The daily limit, counted in one statement so two requests cannot both take
  # the last unit (AST-49).
  module Quota
    def self.today(settings: Settings.current)
      Time.current.in_time_zone(settings.limit_time_zone).to_date
    end

    # True when a unit was taken, false when the day is spent.
    def self.consume!(user_id, day, limit:)
      sql = ApplicationRecord.sanitize_sql([
        "INSERT INTO assistant_daily_usages (user_id, day, count) VALUES (?, ?, 1) " \
        "ON CONFLICT (user_id, day) DO UPDATE SET count = assistant_daily_usages.count + 1 " \
        "WHERE assistant_daily_usages.count < ? RETURNING count", user_id, day, limit
      ])
      # exec_query: it writes, so the query cache must never answer it.
      ApplicationRecord.connection.exec_query(sql).rows.any?
    end

    def self.release!(user_id, day)
      sql = ApplicationRecord.sanitize_sql([
        "UPDATE assistant_daily_usages SET count = count - 1 WHERE user_id = ? AND day = ? AND count > 0", user_id, day
      ])
      ApplicationRecord.connection.update(sql)
    end

    def self.used(user_id, day)
      ApplicationRecord.connection.select_value(ApplicationRecord.sanitize_sql(
        [ "SELECT count FROM assistant_daily_usages WHERE user_id = ? AND day = ?", user_id, day ])).to_i
    end
  end
end
