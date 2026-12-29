require "net/http"

module Ai
  module Chat
    # What the network adapters share. Errors carry only their kind: nothing
    # sent or received, so no key and no text reaches a log (AST-39).
    class Http
      Reply = Data.define(:status, :body)

      def initialize(choice, transport: nil)
        @choice = choice
        @transport = transport || method(:perform)
      end

      private
        def call(verb, path, timeout:, headers: {}, body: nil)
          base = (@choice.base_url.presence || self.class::BASE_URL).chomp("/").delete_suffix("/v1")
          @transport.call(verb, URI.parse("#{base}/#{path}"), headers, body&.to_json, timeout)
        rescue Timeout::Error
          raise Error.new(:timeout)
        rescue IOError, SystemCallError, SocketError, Net::ProtocolError, Net::HTTPBadResponse, OpenSSL::SSL::SSLError, URI::Error
          raise Error.new(:network)
        end

        def parse(reply)
          case reply.status
          when 200..299 then JSON.parse(reply.body)
          when 401, 403 then raise Error.new(:auth)
          when 402, 429 then raise Error.new(:quota)
          else raise Error.new(:provider, code: "http_#{reply.status.to_i}")
          end
        rescue JSON::ParserError
          raise Error.new(:invalid_output, code: "malformed")
        end

        def answer(text, input_tokens:, output_tokens:)
          raise Error.new(:invalid_output, code: "empty", input_tokens:, output_tokens:) if text.blank?

          Response.new(text:, input_tokens:, output_tokens:)
        end

        def with_schema(system, schema)
          "#{system}\n\nResponda somente com um objeto JSON que siga este esquema:\n#{schema.to_json}"
        end

        def perform(verb, uri, headers, json, timeout)
          response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                                     open_timeout: timeout, read_timeout: timeout, write_timeout: timeout) do |http|
            http.send_request(verb.to_s.upcase, uri.request_uri, json, { "Content-Type" => "application/json" }.merge(headers))
          end
          Reply.new(status: response.code.to_i, body: response.body.to_s)
        end
    end
  end
end
