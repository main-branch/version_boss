# frozen_string_literal: true

require 'tmpdir'

RSpec.describe VersionBoss::Gem::CommandLine do
  describe '#set' do
    subject { described_class.start(['set', *args]) }

    let(:args) { %w[1.2.3.pre1] }

    around do |example|
      Dir.mktmpdir do |dir|
        Dir.chdir(dir) { example.run }
      end
    end

    it 'fails without creating a missing version file' do
      expect { subject }.to exit_with(1, "version file not found or is not valid\n")
      expect(File.exist?('VERSION')).to be(false)
    end

    context 'with a version file' do
      before { File.write('VERSION', "2.0.0\n") }

      it 'sets and prints the exact requested version, even when it is lower' do
        expect { subject }.to output("1.2.3.pre1\n").to_stdout
        expect(File.read('VERSION')).to eq("1.2.3.pre1\n")
      end

      context 'with --dry-run' do
        let(:args) { %w[1.2.3 --dry-run] }

        it 'prints the new version without writing it' do
          expect { subject }.to output("1.2.3\n").to_stdout
          expect(File.read('VERSION')).to eq("2.0.0\n")
        end
      end

      context 'with --quiet' do
        let(:args) { %w[1.2.3 --quiet] }

        it 'writes the version without printing it' do
          expect { subject }.to output('').to_stdout
          expect(File.read('VERSION')).to eq("1.2.3\n")
        end
      end

      context 'with an invalid version' do
        let(:args) { %w[invalid] }

        it 'reports the error and leaves the version file untouched' do
          expect { subject }.to exit_with(1, "Not a valid version string: invalid\n")
          expect(File.read('VERSION')).to eq("2.0.0\n")
        end
      end
    end
  end
end
