
#
# Provide `obj.nsp` and `obj.nsp!` for precise method inspection.
#

# AF: TODO: Убрал после окончания отладки.
require "digest/md5"
require "pathname"

# AF: TODO: Fin.

-> { fn = __FILE__; dg = Digest::MD5.hexdigest(fn); ih = dg[0..7].to_i(16); cols = (0..1).map { |c1| (31..37).map { |c2| "#{c1};#{c2}" } }.flatten(1); p = Pathname(fn); puts "\e[1;33;44mtrk\e[0m \e[#{cols[ih%cols.size]}m#{dg[0..3]} #{p.relative_path_from(p.dirname.dirname.dirname)}\e[0m ↑" }.call

# "k load".
# AF: TODO: Fin.
def kl
  load ENV['HOME'] + "/.irbrc"
end

def kla
  kl && a
end

# Тестовый код.
# AF: TODO: Fin.
def a
  dt = -> (*args) { m = "#{__method__}()"; cl = caller_locations[0]; p = Pathname(cl.path); l = "#{p.relative_path_from(p.dirname.dirname.dirname)}:#{cl.lineno}"; pfx = "\e[1;34m#{l}\e[1;32m #{m}:\e[0m "; out = nil; args.each { |v| puts "#{pfx}#{v.is_a?(String) ? v : v.inspect}"; out = v }; out } # AF: TODO: CUP.
  dt.("hey")
  Shmass.nsp :grep, //
end



# Тестовый класс, у которого есть ненастоящий +_methods+.
# AF: TODO: Fin.
class Shmass
  # Просто неверный, по arity вызова.
  def self.kaka_methods
    dt = -> (*args) { m = "#{__method__}()"; cl = caller_locations[0]; p = Pathname(cl.path); l = "#{p.relative_path_from(p.dirname.dirname.dirname)}:#{cl.lineno}"; pfx = "\e[1;34m#{l}\e[1;32m #{m}:\e[0m "; out = nil; args.each { |v| puts "#{pfx}#{v.is_a?(String) ? v : v.inspect}"; out = v }; out } # AF: TODO: CUP.
    dt.("hey")
    :shmethods!
  end

  # Принимает любые аргументы, но возвращает лажу.
  def self.saka_methods(is_true)
    dt = -> (*args) { m = "#{__method__}()"; cl = caller_locations[0]; p = Pathname(cl.path); l = "#{p.relative_path_from(p.dirname.dirname.dirname)}:#{cl.lineno}"; pfx = "\e[1;34m#{l}\e[1;32m #{m}:\e[0m "; out = nil; args.each { |v| puts "#{pfx}#{v.is_a?(String) ? v : v.inspect}"; out = v }; out } # AF: TODO: CUP.
    dt.("hey")
    # [:kek]
    # "shmek"
    [:kk, :mkk, 10]
  end
end










module Nsp
  # Handle as per the usage text.
  # @param [Symbol | String | nil] meth Method to be called on M-method result.
  def nsp(meth = nil, *args, &block)
    _nsp(true, meth, *args, &block)
  end

  # Handle as per the usage text.
  # @param [Symbol | String | nil] meth Method to be called on M-method result.
  def nsp!(meth = nil, *args, &block)
    _nsp(false, meth, *args, &block)
  end

  private

  # Actuall inspect, filter and print.
  # @param [Boolean] tf Argument of each M-method call.
  # @param [Symbol | String | nil] meth Method to be called on M-method result.
  def _nsp(tf, meth = nil, *args, &block)
    dt = -> (*args) { m = "#{__method__}()"; cl = caller_locations[0]; p = Pathname(cl.path); l = "#{p.relative_path_from(p.dirname.dirname.dirname)}:#{cl.lineno}"; pfx = "\e[1;34m#{l}\e[1;32m #{m}:\e[0m "; out = nil; args.each { |v| puts "#{pfx}#{v.is_a?(String) ? v : v.inspect}"; out = v }; out } # AF: TODO: CUP.

    # Colors.
    c = -> (code) { "\e[#{code}m" }
    ch = c.("1;33")   # Heading.
    cm = c.("33")     # Method.
    cre = c.("31")    # Result, error.
    cro = c.("32")    # Result, ok.
    cz = c.("")       # Reset. Same for all.

    # Incorrect call? Show help.
    if !meth
      puts <<-EOT
#{ch}USAGE: <obj>.nsp(<meth>, [...args])#{cz}

#{ch}EXAMPLES:#{cz}

* 5.nsp :to_a
* 5.nsp! :to_a
* Class.nsp :grep, /inst/
* [].nsp :grep, /each/

EOT
      return nil
    end

    # Get available M-method names.
    mmeths = methods.grep(/_methods$/).sort
    dt.("mmeths #{mmeths.inspect}")

    #
    # Accumulate M-method results.
    #

    # @return [Array<[Symbol, Array<Symbol>]>]
    accu = []

    # Iterate.
    # There could be methods which end with `_methods`, but aren't M-methods.
    # E.g., older ActiveRecord has some.
    # If they fail or return something other than what we expect, we silently discard such result.
    mmeths.each do |mm|
      begin
        # Call the apparent M-method, expecting to get an array of method names as Symbol.
        ar = case mm
        when :undefined_instance_methods
          # У этого нет аргумента.
          public_send(mm)
        else
          public_send(mm, tf)
        end
      rescue => e
        # Method call failed. Just go for another loop.
        dt.("#{mm} call failed: #{e.message}")
        next
      end

      #
      # Validate `ar`.
      #

      unless ar.is_a? Array
        dt.("#{mm} not an Array")
        next
      end

      unless ar.all? { |elem| elem.is_a? Symbol }
        dt.("#{mm} not an Array of Symbol")
        next
      end

      # Looks good, sort & store.
      accu << [mm, ar.sort]
    end

    # Print the result.
    accu.each_with_index do |elem, i|
      mm, ar = elem

      puts "#{cm}#{i + 1}. #{mm}#{cz}"

      # Process the array, print informative result.
      begin
        res = ar.public_send(meth, *args, &block)
        puts "#{cro}#{res.inspect}#{cz}"
      rescue => e
        puts "#{cre}#{e.inspect}#{cz}"
      end

      # Print the separator line.
      puts
    end

    nil
  end
end

class Object
  include Nsp
end

-> { fn = __FILE__; dg = Digest::MD5.hexdigest(fn); ih = dg[0..7].to_i(16); cols = (0..1).map { |c1| (31..37).map { |c2| "#{c1};#{c2}" } }.flatten(1); p = Pathname(fn); puts "\e[1;33;44mtrk\e[0m \e[#{cols[ih%cols.size]}m#{dg[0..3]} #{p.relative_path_from(p.dirname.dirname.dirname)}\e[0m ↓" }.call
